import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/utils/geo.dart';
import '../../../learning/domain/entities/cohort_session.dart';

/// OpenStreetMap view of the venue and, when we have it, the learner's own
/// position, joined by a line. Tiles need no API key, so the demo shows a real
/// map instead of placeholder text.
class VenueMapPreview extends StatelessWidget {
  const VenueMapPreview({super.key, required this.session, this.userPosition});

  final CohortSession session;
  final GeoCoordinate? userPosition;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final venue = LatLng(session.location.latitude, session.location.longitude);
    final user = userPosition == null
        ? null
        : LatLng(userPosition!.latitude, userPosition!.longitude);
    final centre = user ?? venue;
    final distance = userPosition == null ? null : userPosition!.distanceTo(session.location);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 230,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: centre,
                initialZoom: user == null ? 15.5 : 14,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.globaltech.talentlink',
                ),
                if (user != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [user, venue],
                        strokeWidth: 3,
                        color: colors.primary.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: venue,
                      width: 44,
                      height: 44,
                      child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                    ),
                    if (user != null)
                      Marker(
                        point: user,
                        width: 34,
                        height: 34,
                        child: Icon(Icons.my_location, color: colors.primary, size: 26),
                      ),
                  ],
                ),
                const SimpleAttributionWidget(
                  source: Text('OpenStreetMap', style: TextStyle(fontSize: 9)),
                ),
              ],
            ),
            Positioned(
              left: 8,
              top: 8,
              child: _Badge(
                icon: Icons.place_outlined,
                text: distance == null
                    ? 'Venue only: your position is not available yet'
                    : _distanceLabel(distance),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _distanceLabel(double metres) {
    final rounded = metres.round();
    if (rounded >= 1000) return '${(rounded / 1000).toStringAsFixed(1)} km from the venue';
    return '$rounded m from the venue';
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 12, color: Colors.black87)),
        ],
      ),
    );
  }
}
