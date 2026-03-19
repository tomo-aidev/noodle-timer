import 'dart:async';
import 'package:flutter/foundation.dart';
import '../constants.dart';
import '../services/sound_service.dart';

enum TimerPhase { idle, countdown, overtime }

class TimerProvider extends ChangeNotifier {
  TimerPhase _phase = TimerPhase.idle;
  int _targetSeconds = 180;
  int _elapsedMillis = 0;
  bool _isRunning = false;
  Timer? _timer;
  int _lastReminderAt = 0;

  TimerPhase get phase => _phase;
  int get targetSeconds => _targetSeconds;
  int get elapsedSeconds => (_elapsedMillis / 1000).floor();
  bool get isRunning => _isRunning;

  double get progress {
    if (_targetSeconds == 0) return 0;
    return (elapsedSeconds / _targetSeconds).clamp(0.0, 1.0);
  }

  String get status {
    if (_phase == TimerPhase.idle) return '';
    if (_phase == TimerPhase.countdown) return '硬め';
    return '柔らかめ';
  }

  String get displayTime {
    final remaining = _phase == TimerPhase.countdown
        ? _targetSeconds - elapsedSeconds
        : elapsedSeconds - _targetSeconds;
    final absSeconds = remaining.abs();
    final m = (absSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (absSeconds % 60).toString().padLeft(2, '0');
    if (_phase == TimerPhase.overtime) return '+$m:$s';
    return '$m:$s';
  }

  String get countdownDisplay {
    final secs = _targetSeconds - elapsedSeconds;
    if (secs < 0) return '00:00';
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void setTarget(int seconds) {
    if (_isRunning) return;
    _targetSeconds = seconds;
    notifyListeners();
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _phase = TimerPhase.countdown;
    _elapsedMillis = 0;
    _lastReminderAt = 0;
    SoundService.playStart();

    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      _elapsedMillis += 200;
      final elapsed = elapsedSeconds;

      if (_phase == TimerPhase.countdown && elapsed >= _targetSeconds) {
        _phase = TimerPhase.overtime;
        SoundService.startCompleteLoop();
        _lastReminderAt = _targetSeconds;
      }

      if (_phase == TimerPhase.overtime) {
        final overTime = elapsed - _targetSeconds;
        if (overTime > 0 &&
            overTime - (_lastReminderAt - _targetSeconds) >=
                reminderIntervalSeconds &&
            overTime % reminderIntervalSeconds < 1) {
          SoundService.playReminder();
          _lastReminderAt = elapsed;
        }
      }

      notifyListeners();
    });

    notifyListeners();
  }

  Map<String, int> stop() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    SoundService.stopCompleteLoop();
    SoundService.playStop();

    final result = {
      'targetTime': _targetSeconds,
      'actualTime': elapsedSeconds,
      'diff': elapsedSeconds - _targetSeconds,
    };

    notifyListeners();
    return result;
  }

  void reset() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    _phase = TimerPhase.idle;
    _elapsedMillis = 0;
    _lastReminderAt = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
