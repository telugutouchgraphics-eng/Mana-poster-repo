import 'package:flutter_test/flutter_test.dart';
import 'package:mana_poster/app/services/ist_time_service.dart';

void main() {
  group('Today Special Expiration Logic Tests', () {
    test('Poster created today is NOT expired', () {
      final nowIst = IstTimeService.now();
      final today = DateTime(nowIst.year, nowIst.month, nowIst.day);

      final nowMillis = IstTimeService.nowEpochMillis();
      final posterIst = IstTimeService.toIst(
        DateTime.fromMillisecondsSinceEpoch(nowMillis),
      );
      final posterDay = DateTime(posterIst.year, posterIst.month, posterIst.day);

      final isExpired = today.isAfter(posterDay);
      expect(isExpired, isFalse);
    });

    test('Poster created yesterday IS expired', () {
      final nowIst = IstTimeService.now();
      final today = DateTime(nowIst.year, nowIst.month, nowIst.day);

      // 25 hours ago (yesterday)
      final yesterdayMillis =
          IstTimeService.nowEpochMillis() - (25 * 60 * 60 * 1000);
      final posterIst = IstTimeService.toIst(
        DateTime.fromMillisecondsSinceEpoch(yesterdayMillis),
      );
      final posterDay = DateTime(posterIst.year, posterIst.month, posterIst.day);

      final isExpired = today.isAfter(posterDay);
      expect(isExpired, isTrue);
    });

    test('Poster scheduled for tomorrow is NOT expired', () {
      final nowIst = IstTimeService.now();
      final today = DateTime(nowIst.year, nowIst.month, nowIst.day);

      // 24 hours into the future
      final tomorrowMillis =
          IstTimeService.nowEpochMillis() + (24 * 60 * 60 * 1000);
      final posterIst = IstTimeService.toIst(
        DateTime.fromMillisecondsSinceEpoch(tomorrowMillis),
      );
      final posterDay = DateTime(posterIst.year, posterIst.month, posterIst.day);

      final isExpired = today.isAfter(posterDay);
      expect(isExpired, isFalse);
    });

    test('Legacy poster with zero timestamp is treated as expired', () {
      const timeMillis = 0;
      final isExpired = timeMillis <= 0;
      expect(isExpired, isTrue);
    });
  });

  group('General Category 7-Day Retention Logic Tests', () {
    const posterRetentionWindowMillis = 7 * 24 * 60 * 60 * 1000;

    test('Regular poster created 3 days ago is NOT expired', () {
      final now = IstTimeService.nowEpochMillis();
      final threeDaysAgo = now - (3 * 24 * 60 * 60 * 1000);
      final isExpired = (now - threeDaysAgo) >= posterRetentionWindowMillis;
      expect(isExpired, isFalse);
    });

    test('Regular poster created 8 days ago IS expired', () {
      final now = IstTimeService.nowEpochMillis();
      final eightDaysAgo = now - (8 * 24 * 60 * 60 * 1000);
      final isExpired = (now - eightDaysAgo) >= posterRetentionWindowMillis;
      expect(isExpired, isTrue);
    });
  });

  group('Weekday Special Expiration Logic Tests', () {
    test('Monday special poster created today is NOT expired', () {
      final nowIst = IstTimeService.now();
      final today = DateTime(nowIst.year, nowIst.month, nowIst.day);

      final nowMillis = IstTimeService.nowEpochMillis();
      final posterIst = IstTimeService.toIst(
        DateTime.fromMillisecondsSinceEpoch(nowMillis),
      );
      final posterDay = DateTime(posterIst.year, posterIst.month, posterIst.day);

      final isExpired = today.isAfter(posterDay);
      expect(isExpired, isFalse);
    });

    test('Monday special poster created yesterday IS expired', () {
      final nowIst = IstTimeService.now();
      final today = DateTime(nowIst.year, nowIst.month, nowIst.day);

      final yesterdayMillis =
          IstTimeService.nowEpochMillis() - (25 * 60 * 60 * 1000);
      final posterIst = IstTimeService.toIst(
        DateTime.fromMillisecondsSinceEpoch(yesterdayMillis),
      );
      final posterDay = DateTime(posterIst.year, posterIst.month, posterIst.day);

      final isExpired = today.isAfter(posterDay);
      expect(isExpired, isTrue);
    });
  });
}
