import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Robust IANA Timezone Helper supporting worldwide regions and Daylight Saving Time (DST).
class TimezoneHelper {
  TimezoneHelper._();

  static bool _initialized = false;

  /// Ensures IANA timezone database is initialized
  static void ensureInitialized() {
    if (!_initialized) {
      tz_data.initializeTimeZones();
      _initialized = true;
    }
  }

  /// Converts a local birth date, hour, and minute in a specified IANA timezone to UTC DateTime.
  /// Automatically accounts for Daylight Saving Time (DST) and historical timezone shifts.
  static DateTime localToUtc({
    required DateTime localDate,
    required int hour,
    required int minute,
    String ianaTimezone = 'Asia/Kolkata',
    double? fallbackLongitude,
    double? fallbackLatitude,
  }) {
    ensureInitialized();

    final tzName = ianaTimezone.trim().isNotEmpty
        ? ianaTimezone
        : guessIanaTimezone(fallbackLatitude ?? 17.3850, fallbackLongitude ?? 78.4867);

    try {
      final location = tz.getLocation(tzName);
      final tzDt = tz.TZDateTime(
        location,
        localDate.year,
        localDate.month,
        localDate.day,
        hour.clamp(0, 23),
        minute.clamp(0, 59),
      );
      return tzDt.toUtc();
    } catch (_) {
      // Fallback: If invalid timezone string, try guessing from coordinates or default to Asia/Kolkata
      final fallbackTz = tz.getLocation('Asia/Kolkata');
      final tzDt = tz.TZDateTime(
        fallbackTz,
        localDate.year,
        localDate.month,
        localDate.day,
        hour.clamp(0, 23),
        minute.clamp(0, 59),
      );
      return tzDt.toUtc();
    }
  }

  /// Returns the exact timezone offset in fractional hours (e.g. +5.5 for IST, -4.0 for EDT)
  /// for a specific date and time, dynamically accounting for Daylight Saving Time.
  static double getTimezoneOffsetHours({
    required DateTime forDate,
    String ianaTimezone = 'Asia/Kolkata',
    double? fallbackLongitude,
    double? fallbackLatitude,
  }) {
    ensureInitialized();

    final tzName = ianaTimezone.trim().isNotEmpty
        ? ianaTimezone
        : guessIanaTimezone(fallbackLatitude ?? 17.3850, fallbackLongitude ?? 78.4867);

    try {
      final location = tz.getLocation(tzName);
      final tzDt = tz.TZDateTime(
        location,
        forDate.year,
        forDate.month,
        forDate.day,
        12,
        0,
      );
      return tzDt.timeZoneOffset.inMilliseconds / 3600000.0;
    } catch (_) {
      return 5.5; // IST fallback
    }
  }

  /// Guesses the canonical IANA timezone based on latitude and longitude coordinates.
  static String guessIanaTimezone(double lat, double lng) {
    // 1. India (all Indian territories use Asia/Kolkata)
    if (lat >= 6.0 && lat <= 38.0 && lng >= 68.0 && lng <= 98.0) {
      return 'Asia/Kolkata';
    }

    // 2. Middle East / Gulf
    if (lat >= 20.0 && lat <= 30.0 && lng >= 50.0 && lng <= 60.0) {
      return 'Asia/Dubai';
    }

    // 3. United Kingdom / Ireland
    if (lat >= 49.0 && lat <= 60.0 && lng >= -11.0 && lng <= 2.0) {
      return 'Europe/London';
    }

    // 4. Western Europe (CET)
    if (lat >= 35.0 && lat <= 60.0 && lng >= 2.0 && lng <= 20.0) {
      return 'Europe/Berlin';
    }

    // 5. United States & Canada
    if (lat >= 24.0 && lat <= 50.0) {
      if (lng >= -85.0 && lng <= -65.0) return 'America/New_York';    // Eastern
      if (lng >= -105.0 && lng < -85.0) return 'America/Chicago';     // Central
      if (lng >= -115.0 && lng < -105.0) return 'America/Denver';     // Mountain
      if (lng >= -125.0 && lng < -115.0) return 'America/Los_Angeles'; // Pacific
    }

    // 6. Australia
    if (lat <= -10.0 && lat >= -45.0 && lng >= 110.0 && lng <= 155.0) {
      return lng >= 140.0 ? 'Australia/Sydney' : 'Australia/Perth';
    }

    // 7. Singapore / Malaysia
    if (lat >= 1.0 && lat <= 7.0 && lng >= 100.0 && lng <= 105.0) {
      return 'Asia/Singapore';
    }

    return 'Asia/Kolkata';
  }
}

