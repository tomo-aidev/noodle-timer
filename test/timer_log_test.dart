import 'package:flutter_test/flutter_test.dart';
import 'package:noodle_timer/models/timer_log.dart';

void main() {
  group('TimerLog', () {
    test('toMap and fromMap roundtrip', () {
      final log = TimerLog(
        id: 1,
        timestamp: '2026-03-19T14:30:00.000',
        targetTime: 180,
        actualTime: 185,
        diff: 5,
        noodleName: 'カップ麺',
      );

      final map = log.toMap();
      final restored = TimerLog.fromMap(map);

      expect(restored.id, 1);
      expect(restored.timestamp, '2026-03-19T14:30:00.000');
      expect(restored.targetTime, 180);
      expect(restored.actualTime, 185);
      expect(restored.diff, 5);
      expect(restored.noodleName, 'カップ麺');
    });

    test('timestamp is ISO8601 parseable', () {
      final now = DateTime.now();
      final log = TimerLog(
        timestamp: now.toIso8601String(),
        targetTime: 180,
        actualTime: 180,
        diff: 0,
        noodleName: 'カップ麺',
      );

      final parsed = DateTime.parse(log.timestamp);
      expect(parsed.year, now.year);
      expect(parsed.month, now.month);
      expect(parsed.day, now.day);
      expect(parsed.hour, now.hour);
      expect(parsed.minute, now.minute);
    });

    test('ISO8601 timestamp works with string comparison for date queries', () {
      final todayStr = DateTime.now().toIso8601String().substring(0, 10);
      final logTimestamp = DateTime.now().toIso8601String();
      expect(logTimestamp.compareTo(todayStr) >= 0, true);
    });
  });

  group('Stop-then-log flow (unit)', () {
    test('simulates timer stop -> log creation -> analytics query match', () {
      // Simulate: user presses stop
      const targetTime = 180;
      const actualTime = 185;
      const diff = 5;

      // Log created at stop time with ISO8601
      final now = DateTime.now();
      final log = TimerLog(
        timestamp: now.toIso8601String(),
        targetTime: targetTime,
        actualTime: actualTime,
        diff: diff,
        noodleName: 'カップ麺',
      );

      // Verify log fields
      expect(log.targetTime, 180);
      expect(log.actualTime, 185);
      expect(log.diff, 5);

      // Verify timestamp is valid ISO8601
      expect(DateTime.parse(log.timestamp).day, now.day);
    });
  });

  group('Analytics query compatibility', () {
    test('weekly query: log created today matches this week', () {
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      final weekStartStr = weekStart.toIso8601String().substring(0, 10);

      final logTimestamp = now.toIso8601String();
      expect(logTimestamp.compareTo(weekStartStr) >= 0, true);
    });

    test('daily query: log created today matches today', () {
      final now = DateTime.now();
      final todayStr = now.toIso8601String().substring(0, 10);
      final tomorrowStr = now
          .add(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10);

      final logTimestamp = now.toIso8601String();
      expect(logTimestamp.compareTo(todayStr) >= 0, true);
      expect(logTimestamp.compareTo(tomorrowStr) < 0, true);
    });

    test('hourly distribution: can extract hour from ISO8601', () {
      final now = DateTime.now();
      final logTimestamp = now.toIso8601String();
      final parsed = DateTime.parse(logTimestamp);
      expect(parsed.hour, now.hour);
      expect(parsed.hour >= 0 && parsed.hour < 24, true);
    });

    test('monthly query: log matches current month', () {
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final nextMonth = DateTime(now.year, now.month + 1, 1);

      final monthStartStr = monthStart.toIso8601String().substring(0, 10);
      final nextMonthStr = nextMonth.toIso8601String().substring(0, 10);
      final logTimestamp = now.toIso8601String();

      expect(logTimestamp.compareTo(monthStartStr) >= 0, true);
      expect(logTimestamp.compareTo(nextMonthStr) < 0, true);
    });

    test('yearly query: log matches current year', () {
      final now = DateTime.now();
      final yearStart = DateTime(now.year, 1, 1);
      final yearEnd = DateTime(now.year + 1, 1, 1);

      final yearStartStr = yearStart.toIso8601String().substring(0, 10);
      final yearEndStr = yearEnd.toIso8601String().substring(0, 10);
      final logTimestamp = now.toIso8601String();

      expect(logTimestamp.compareTo(yearStartStr) >= 0, true);
      expect(logTimestamp.compareTo(yearEndStr) < 0, true);
    });

    test('multiple logs on same day all match daily query', () {
      final now = DateTime.now();
      final todayStr = now.toIso8601String().substring(0, 10);
      final tomorrowStr = now
          .add(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10);

      // Simulate 3 logs at different times today
      final times = [
        DateTime(now.year, now.month, now.day, 8, 30),
        DateTime(now.year, now.month, now.day, 12, 0),
        DateTime(now.year, now.month, now.day, 22, 15),
      ];

      for (final t in times) {
        final ts = t.toIso8601String();
        expect(ts.compareTo(todayStr) >= 0, true,
            reason: '$ts should be >= $todayStr');
        expect(ts.compareTo(tomorrowStr) < 0, true,
            reason: '$ts should be < $tomorrowStr');
      }
    });
  });
}
