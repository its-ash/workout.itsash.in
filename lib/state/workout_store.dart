import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/profile.dart';
import '../core/sessions.dart';

/// Selected variant profile, split, progressive cycle week, session day, set
/// tracking, weekly completion markers, and the wall-clock session timer.
class WorkoutStore extends ChangeNotifier {
  WorkoutStore._(this._prefs, {DateTime Function()? now}) : _now = now ?? DateTime.now {
    _profile = WorkoutProfile.byName(_prefs.getString(_kProfile)) ?? WorkoutProfile.male;
    _split = SplitKind.byName(_prefs.getString(_kSplit)) ?? SplitKind.upperLower4;
    _week = _split.hasWeeklyCycle ? (_prefs.getInt(_kWeek) ?? 1).clamp(1, 5) : 1;
    final pool = sessionsFor(_split, week: _week, profile: _profile);
    final saved = _prefs.getString(_kSession);
    _sessionId = pool.any((s) => s.id == saved) ? saved! : pool.first.id;
    _completedIds = (_prefs.getStringList(_kCompleted) ?? const []).toSet();

    final start = _prefs.getInt(_kStart);
    if (start != null) {
      _startedAt = DateTime.fromMillisecondsSinceEpoch(start);
      _current = (_prefs.getInt(_kCurrent) ?? 0).clamp(0, session.exercises.length);
      _restoreSets();
      _startTicker();
    }
  }

  static const _kProfile = 'workout_profile_v1';
  static const _kSplit = 'split_kind_v2';
  static const _kWeek = 'cycle_week_v2';
  static const _kSession = 'session_id_v2';
  static const _kCompleted = 'completed_sessions_v2';
  static const _kStart = 'session_start_ms';
  static const _kCurrent = 'session_current';
  static const _kSets = 'session_sets_done';

  final SharedPreferences _prefs;
  final DateTime Function() _now;

  late WorkoutProfile _profile;
  late SplitKind _split;
  late int _week;
  late String _sessionId;
  late Set<String> _completedIds;
  DateTime? _startedAt;
  int _current = 0;
  final Map<int, int> _setsDone = {};
  Timer? _ticker;

  static Future<WorkoutStore> load() async => WorkoutStore._(await SharedPreferences.getInstance());

  @visibleForTesting
  static WorkoutStore forTest(SharedPreferences prefs, {DateTime Function()? now}) => WorkoutStore._(prefs, now: now);

  WorkoutProfile get profile => _profile;
  SplitKind get split => _split;
  int get week => _week;
  WorkoutSession get session => sessionById(_sessionId, profile: _profile);
  List<WorkoutSession> get currentWeekSessions => sessionsFor(_split, week: _week, profile: _profile);

  bool get isActive => _startedAt != null;
  DateTime? get startedAt => _startedAt;
  int get current => _current;
  bool get allDone => isActive && _current >= session.exercises.length;

  /// Seconds since Start.
  int get elapsed => _startedAt == null ? 0 : max(0, _now().difference(_startedAt!).inSeconds);

  bool isSessionCompleted(String sessionId) => _completedIds.contains(sessionId);

  int get completedInCurrentWeek => currentWeekSessions.where((s) => _completedIds.contains(s.id)).length;

  int setsDoneFor(int exerciseIndex) => _setsDone[exerciseIndex] ?? 0;

  int get totalCompletedSets {
    var total = 0;
    for (final e in _setsDone.entries) {
      if (e.key >= 0 && e.key < session.exercises.length && !session.exercises[e.key].isCardio) {
        total += e.value;
      }
    }
    return total;
  }

  /// Switches between Male and Female training variants, adapting exercises,
  /// schedules, coaching rules, and theme palette while keeping the same day slot.
  void selectProfile(WorkoutProfile nextProfile) {
    if (isActive || nextProfile == _profile) return;
    final currentDayCode = session.dayCode;
    _profile = nextProfile;
    _week = _split.hasWeeklyCycle ? _week.clamp(1, 5) : 1;
    final pool = sessionsFor(_split, week: _week, profile: _profile);
    final match = pool.where((s) => s.dayCode == currentDayCode).firstOrNull;
    _sessionId = (match ?? pool.first).id;
    _persistSelection();
    notifyListeners();
  }

  /// Switches training split (e.g. 4-Day U/L, 4-Day Targeted, 3-Day Full-Body, 5-Day Hybrid, 6-Day).
  void selectSplit(SplitKind nextSplit) {
    if (isActive || nextSplit == _split) return;
    _split = nextSplit;
    _week = nextSplit.hasWeeklyCycle ? _week.clamp(1, 5) : 1;
    final pool = sessionsFor(_split, week: _week, profile: _profile);
    _sessionId = pool.first.id;
    _persistSelection();
    notifyListeners();
  }

  /// Switches progressive rotation week (1..5) while keeping the same day slot.
  void selectWeek(int nextWeek) {
    if (isActive || !_split.hasWeeklyCycle) return;
    final clamped = nextWeek.clamp(1, 5);
    if (clamped == _week) return;
    final currentDayCode = session.dayCode;
    _week = clamped;
    final pool = sessionsFor(_split, week: _week, profile: _profile);
    final match = pool.where((s) => s.dayCode == currentDayCode).firstOrNull;
    _sessionId = (match ?? pool.first).id;
    _persistSelection();
    notifyListeners();
  }

  /// Selects a specific session by id (syncing profile, split, and week if needed).
  void selectSession(String id) {
    if (isActive) return;
    final target = workoutSessions.where((s) => s.id == id).firstOrNull;
    if (target == null) return;
    _profile = target.profile;
    _split = target.split;
    _week = target.week;
    _sessionId = target.id;
    _persistSelection();
    notifyListeners();
  }

  /// Selects a session in the current split & week by its `dayCode`.
  void selectDayCode(String dayCode) {
    if (isActive) return;
    final match = currentWeekSessions.where((s) => s.dayCode == dayCode).firstOrNull;
    if (match == null) return;
    _sessionId = match.id;
    _persistSelection();
    notifyListeners();
  }

  /// Steps to the next lifting day in the current week, wrapping around.
  void nextSession() {
    if (isActive) return;
    final pool = currentWeekSessions;
    final idx = pool.indexWhere((s) => s.id == _sessionId);
    _sessionId = pool[(idx + 1) % pool.length].id;
    _persistSelection();
    notifyListeners();
  }

  /// Clears completion badges for the currently selected week.
  void clearWeekCompletion() {
    final ids = currentWeekSessions.map((s) => s.id).toSet();
    _completedIds.removeAll(ids);
    _prefs.setStringList(_kCompleted, _completedIds.toList());
    notifyListeners();
  }

  /// Toggles set [setNumber] (1-based) for [exerciseIndex].
  /// Returns true when the set was newly marked complete (to start rest timer).
  bool toggleSet(int exerciseIndex, int setNumber) {
    if (!isActive || exerciseIndex < 0 || exerciseIndex >= session.exercises.length) return false;
    final maxSets = session.exercises[exerciseIndex].sets;
    final clamped = setNumber.clamp(1, maxSets);
    final prev = _setsDone[exerciseIndex] ?? 0;
    final next = clamped <= prev ? clamped - 1 : clamped;
    _setsDone[exerciseIndex] = next;
    _persistSets();
    notifyListeners();
    return next > prev;
  }

  /// Marks the current exercise done and advances to the next exercise.
  void completeCurrent() {
    if (!isActive) return;
    if (_current < session.exercises.length) {
      _setsDone[_current] = session.exercises[_current].sets;
      _persistSets();
    }
    _setCurrent(_current + 1);
  }

  /// Steps back to the previous exercise.
  void previous() => _setCurrent(_current - 1);

  /// Jumps to exercise [i].
  void goTo(int i) => _setCurrent(i);

  void _setCurrent(int i) {
    if (!isActive) return;
    final next = i.clamp(0, session.exercises.length);
    if (next == _current) return;
    _current = next;
    _prefs.setInt(_kCurrent, next);
    notifyListeners();
  }

  void start() {
    if (isActive) return;
    _startedAt = _now();
    _current = 0;
    _setsDone.clear();
    _prefs.setInt(_kStart, _startedAt!.millisecondsSinceEpoch);
    _prefs.setInt(_kCurrent, 0);
    _prefs.remove(_kSets);
    _startTicker();
    notifyListeners();
  }

  /// Stops the session clock and records completion if any progress was logged.
  ({DateTime begin, DateTime end, int completedSets})? stop({bool markCompleted = true}) {
    final begin = _startedAt;
    if (begin == null) return null;
    final end = _now();
    final setsLogged = totalCompletedSets;
    if (markCompleted && (setsLogged > 0 || _current > 0 || end.difference(begin).inSeconds >= 60)) {
      _completedIds.add(_sessionId);
      _prefs.setStringList(_kCompleted, _completedIds.toList());
    }
    _startedAt = null;
    _ticker?.cancel();
    _ticker = null;
    _current = 0;
    _setsDone.clear();
    _prefs.remove(_kStart);
    _prefs.remove(_kCurrent);
    _prefs.remove(_kSets);
    notifyListeners();
    return (begin: begin, end: end, completedSets: setsLogged);
  }

  void _persistSelection() {
    _prefs.setString(_kProfile, _profile.name);
    _prefs.setString(_kSplit, _split.name);
    _prefs.setInt(_kWeek, _week);
    _prefs.setString(_kSession, _sessionId);
  }

  void _persistSets() {
    final encoded = jsonEncode({for (final e in _setsDone.entries) '${e.key}': e.value});
    _prefs.setString(_kSets, encoded);
  }

  void _restoreSets() {
    _setsDone.clear();
    final raw = _prefs.getString(_kSets);
    if (raw == null) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      for (final e in map.entries) {
        final idx = int.tryParse(e.key);
        final val = e.value is int ? e.value as int : null;
        if (idx != null && val != null && idx >= 0 && idx < session.exercises.length) {
          _setsDone[idx] = val.clamp(0, session.exercises[idx].sets);
        }
      }
    } catch (_) {
      // Ignore malformed legacy state.
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
