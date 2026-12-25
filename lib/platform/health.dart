import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:theme/theme.dart';

Future<String?> _call(String method, [Map<String, Object>? args]) async {
  try {
    return await const MethodChannel('workout/health').invokeMethod<String>(method, args);
  } on PlatformException {
    return 'Health Connect unavailable';
  } on MissingPluginException {
    return null;
  }
}

Future<String?> saveExercise(String title, DateTime start, DateTime end, {String notes = '', String cardio = ''}) =>
    _call('save', {
      'title': title,
      'start': start.millisecondsSinceEpoch,
      'end': end.millisecondsSinceEpoch,
      'notes': notes,
      'cardio': cardio,
    });

class HealthSection extends StatefulWidget {
  const HealthSection({super.key});
  @override
  State<HealthSection> createState() => _HealthSectionState();
}

class _HealthSectionState extends State<HealthSection> {
  String status = 'Checking…';
  bool busy = false;
  late final AppLifecycleListener listener;
  @override
  void initState() {
    super.initState();
    listener = AppLifecycleListener(onResume: () => run('status'));
    run('status');
  }

  @override
  void dispose() {
    listener.dispose();
    super.dispose();
  }

  Future<void> run(String action) async {
    if (busy) return;
    busy = true;
    final value = await _call(action);
    busy = false;
    if (mounted && value != null) setState(() => status = value);
  }

  @override
  Widget build(BuildContext context) {
    final connected = status.startsWith('Connected');
    return UiListGroup(
      header: 'Google Health',
      children: [
        UiListTile(
          'Health Connect',
          icon: Icons.favorite_outline,
          subtitle:
              '$status\nShare completed workouts, set counts and standalone cardio. Enable exercise access in Google Health → Connections → Partner apps.',
          maxSubtitleLines: 7,
          onTap: () => run('status'),
        ),
        UiListTile(
          connected ? 'Disconnect' : 'Connect and auto-sync',
          onTap: () => run(connected ? 'disconnect' : 'connect'),
        ),
        if (status == 'Permission required') UiListTile('Stop syncing', onTap: () => run('disconnect')),
        UiListTile('Manage health permissions', onTap: () => run('manage')),
      ],
    );
  }
}
