package com.itsash.workout

import android.app.Activity
import android.app.AlertDialog
import android.content.Context
import android.content.Intent
import android.os.Bundle
import androidx.fragment.app.FragmentActivity
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.metadata.Device
import androidx.health.connect.client.records.metadata.Metadata
import androidx.lifecycle.lifecycleScope
import androidx.work.*
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.launch
import java.time.Instant
import java.time.ZoneId

private const val permission = "android.permission.health.WRITE_EXERCISE"
private const val tag = "health"
private fun Context.settings() = getSharedPreferences(tag, Context.MODE_PRIVATE)

class HealthPrivacy : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        AlertDialog.Builder(this).setTitle("Workout privacy")
            .setMessage("With your permission, Workout writes completed exercise names, times and set counts to Health Connect. Apps you authorize, including Google Health, can read these records. Workout reads no health records. Disconnect in Settings to stop sharing. Delete saved records in Health Connect.")
            .setPositiveButton("Close", null).setOnDismissListener { finish() }.show()
    }
}

class HealthSync(private val activity: FragmentActivity) {
    private var pending: MethodChannel.Result? = null
    private val prefs = activity.settings()
    private val request = activity.registerForActivityResult(
        PermissionController.createRequestPermissionResultContract()
    ) { grants ->
        val enabled = permission in grants
        prefs.edit().putBoolean("enabled", enabled).apply()
        pending?.success(if (enabled) "Connected" else "Permission denied")
        pending = null
    }

    fun attach(engine: FlutterEngine) {
        MethodChannel(engine.dartExecutor.binaryMessenger, "workout/health").setMethodCallHandler { call, result ->
            activity.lifecycleScope.launch {
                try {
                    val manager = WorkManager.getInstance(activity)
                    val enabled = prefs.getBoolean("enabled", false)
                    when {
                        call.method == "disconnect" -> {
                            prefs.edit().putBoolean("enabled", false).apply()
                            manager.cancelAllWorkByTag(tag)
                            result.success("Disconnected")
                        }
                        call.method == "save" && !enabled -> result.success(null)
                        call.method == "save" -> {
                            val start = requireNotNull(call.argument<Number>("start")).toLong()
                            val end = requireNotNull(call.argument<Number>("end")).toLong()
                            require(end > start)
                            val data = workDataOf("start" to start, "end" to end,
                                "title" to call.argument<String>("title"),
                                "notes" to call.argument<String>("notes"),
                                "cardio" to call.argument<String>("cardio"))
                            val work = OneTimeWorkRequestBuilder<HealthWorker>().setInputData(data).addTag(tag).build()
                            prefs.edit().putString("state", "Queued").apply()
                            manager.enqueueUniqueWork("exercise-$start", ExistingWorkPolicy.KEEP, work)
                            result.success("Queued for Health Connect")
                        }
                        HealthConnectClient.getSdkStatus(activity) != HealthConnectClient.SDK_AVAILABLE ->
                            result.success("Health Connect unavailable")
                        call.method == "manage" -> {
                            activity.startActivity(Intent(HealthConnectClient.ACTION_HEALTH_CONNECT_SETTINGS))
                            result.success(null)
                        }
                        call.method == "connect" && pending == null -> {
                            pending = result
                            request.launch(setOf(permission))
                        }
                        !enabled -> result.success("Disconnected")
                        permission !in HealthConnectClient.getOrCreate(activity).permissionController.getGrantedPermissions() ->
                            result.success("Permission required")
                        else -> result.success("Connected · " + prefs.getString("state", "Ready"))
                    }
                } catch (e: Exception) {
                    if (pending === result) pending = null
                    result.error("health", "Health Connect unavailable", null)
                }
            }
        }
    }
}

class HealthWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        val prefs = applicationContext.settings()
        if (!prefs.getBoolean("enabled", false)) return Result.success()
        val start = Instant.ofEpochMilli(inputData.getLong("start", 0))
        val end = Instant.ofEpochMilli(inputData.getLong("end", 0))
        val zone = ZoneId.systemDefault().rules
        return try {
            val client = HealthConnectClient.getOrCreate(applicationContext)
            val record = ExerciseSessionRecord(
                startTime = start, endTime = end, startZoneOffset = zone.getOffset(start),
                endZoneOffset = zone.getOffset(end), title = inputData.getString("title"),
                notes = inputData.getString("notes"),
                exerciseType = when (inputData.getString("cardio")) {
                    "" -> ExerciseSessionRecord.EXERCISE_TYPE_STRENGTH_TRAINING
                    "hiit_erg" -> ExerciseSessionRecord.EXERCISE_TYPE_HIGH_INTENSITY_INTERVAL_TRAINING
                    "incline_run_hiit", "run_walk" -> ExerciseSessionRecord.EXERCISE_TYPE_RUNNING_TREADMILL
                    else -> ExerciseSessionRecord.EXERCISE_TYPE_WALKING
                },
                metadata = Metadata.activelyRecorded(device = Device(type = Device.TYPE_PHONE), clientRecordId = "workout-$start")
            )
            client.insertRecords(listOf(record))
            prefs.edit().putString("state", "Saved " + java.text.DateFormat.getDateTimeInstance().format(java.util.Date())).apply()
            Result.success()
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            val retry = runAttemptCount < 8 && e !is IllegalArgumentException
            prefs.edit().putString("state", if (retry) "Retry pending" else "Sync failed").apply()
            if (retry) Result.retry() else Result.failure()
        }
    }
}
