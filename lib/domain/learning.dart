import 'dart:math';

class Cohort {
  const Cohort(
    this.id,
    this.title,
    this.venue,
    this.latitude,
    this.longitude,
    this.startsAt,
    this.endsAt,
  );
  final String id, title, venue;
  final double latitude, longitude;
  final DateTime startsAt, endsAt;
}

class CheckInPolicy {
  const CheckInPolicy({required this.radiusMeters});
  final double radiusMeters;
  static double distance(double aLat, double aLng, double bLat, double bLng) {
    const r = 6371000;
    final a = aLat * pi / 180, b = bLat * pi / 180;
    final h =
        pow(sin((b - a) / 2), 2) +
        cos(a) * cos(b) * pow(sin((bLng - aLng) * pi / 360), 2);
    return r * 2 * asin(sqrt(h.clamp(0, 1)));
  }

  String? rejection(Cohort cohort, DateTime now, double lat, double lng) {
    if (!lat.isFinite || !lng.isFinite || lat.abs() > 90 || lng.abs() > 180)
      return 'Location is unavailable.';
    if (now.isBefore(cohort.startsAt) || !now.isBefore(cohort.endsAt))
      return 'Check-in is closed for this session.';
    if (distance(lat, lng, cohort.latitude, cohort.longitude) > radiusMeters)
      return 'You are outside the demo check-in area.';
    return null;
  }
}

abstract interface class LearningRepository {
  Future<List<Cohort>> load();
  Stream<Set<String>> watchProgress();
  Future<void> markComplete(String module);
  Future<void> checkIn(String cohortId);
}
