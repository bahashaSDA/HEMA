import 'dart:math' as math;

/// Local sunset from a church's coordinates (NOAA solar position algorithm).
/// Accurate to about a minute near the equator — more than enough to know when
/// the Sabbath begins and ends.
class Sunset {
  Sunset._();

  /// Sunset (UTC) on the calendar day of [date] at [lat], [lng].
  /// Returns null where the sun does not set (polar regions).
  static DateTime? utc(DateTime date, double lat, double lng) {
    final day = DateTime.utc(date.year, date.month, date.day);
    final n = day.difference(DateTime.utc(date.year, 1, 1)).inDays + 1;
    final gamma = 2 * math.pi / 365 * (n - 1 + 0.5);

    final eqTime = 229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));
    final decl = 0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma) -
        0.002697 * math.cos(3 * gamma) +
        0.00148 * math.sin(3 * gamma);

    final latRad = lat * math.pi / 180;
    final cosHa = math.cos(90.833 * math.pi / 180) / (math.cos(latRad) * math.cos(decl)) -
        math.tan(latRad) * math.tan(decl);
    if (cosHa < -1 || cosHa > 1) return null;
    final ha = math.acos(cosHa) * 180 / math.pi;

    final minutes = 720 - 4 * (lng - ha) - eqTime; // sunset, minutes after 00:00 UTC
    return day.add(Duration(seconds: (minutes * 60).round()));
  }

  /// The next Sabbath window (Friday sunset → Saturday sunset) that has not yet
  /// ended at [now]. [isNow] is true while it is currently the Sabbath.
  static ({DateTime start, DateTime end, bool isNow})? nextSabbath(DateTime now, double lat, double lng) {
    final nowUtc = now.toUtc();
    for (var i = -1; i < 8; i++) {
      final d = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day).add(Duration(days: i));
      if (d.weekday != DateTime.friday) continue;
      final start = utc(d, lat, lng);
      final end = utc(d.add(const Duration(days: 1)), lat, lng);
      if (start == null || end == null) return null;
      if (end.isAfter(nowUtc)) {
        return (start: start, end: end, isNow: !nowUtc.isBefore(start));
      }
    }
    return null;
  }
}
