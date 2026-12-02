import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

/// Wall-clock rest countdown between sets during an active lifting session.
/// Beeps on the last 3 seconds and completion so the lifter can stay off the phone.
class RestTimer extends ChangeNotifier {
  RestTimer({this.onBeep, DateTime Function()? now}) : _now = now ?? DateTime.now;

  final void Function()? onBeep;
  final DateTime Function() _now;

  Timer? _ticker;
  DateTime? _endsAt;
  int _totalSeconds = 0;
  int _remaining = 0;
  bool _completed = false;
  int? _lastBeep;
  String? _label;

  bool get active => _endsAt != null;
  bool get completed => _completed;
  bool get visible => active || _completed;
  int get remaining => _remaining;
  int get totalSeconds => _totalSeconds;
  String? get label => _label;

  double get progress {
    if (_totalSeconds <= 0) return 0;
    if (_completed) return 1;
    return (1 - _remaining / _totalSeconds).clamp(0.0, 1.0);
  }

  void start(int seconds, {String? label}) {
    if (seconds <= 0) return;
    _totalSeconds = seconds;
    _remaining = seconds;
    _completed = false;
    _lastBeep = null;
    _label = label;
    _endsAt = _now().add(Duration(seconds: seconds));
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => sync());
    notifyListeners();
  }

  void adjust(int deltaSeconds) {
    final end = _endsAt;
    if (end == null) return;
    final nextEnd = end.add(Duration(seconds: deltaSeconds));
    final left = nextEnd.difference(_now()).inSeconds;
    if (left <= 0) {
      skip();
      return;
    }
    _endsAt = nextEnd;
    _totalSeconds = max(_totalSeconds, left);
    _remaining = left;
    _lastBeep = null;
    notifyListeners();
  }

  void skip() {
    if (!visible) return;
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
    _remaining = 0;
    _completed = false;
    _lastBeep = null;
    _label = null;
    notifyListeners();
  }

  void sync() {
    final end = _endsAt;
    if (end == null) return;
    final left = end.difference(_now()).inSeconds;
    if (left <= 0) {
      _ticker?.cancel();
      _ticker = null;
      _endsAt = null;
      _remaining = 0;
      _completed = true;
      if (_lastBeep != 0) {
        _lastBeep = 0;
        onBeep?.call();
      }
      notifyListeners();
      return;
    }
    if (left != _remaining) {
      _remaining = left;
      if (left <= 3 && _lastBeep != left) {
        _lastBeep = left;
        onBeep?.call();
      }
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
