import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;

import '../../../../core/config/app_config.dart';
import '../../../learning/domain/entities/cohort_session.dart';

/// Renders the venue marker when a Maps key is configured, and a labelled
/// coordinate placeholder otherwise so the flow is demonstrable without keys.
class VenueMapPreview extends StatelessWidget {
  const VenueMapPreview({super.key, required this.session});

  final CohortSession session;

  @override
  Widget build(BuildContext context) {
    final venue = LatLngPoint(session.location.latitude, session.location.longitude);
    if (!AppConfig.mapsEnabled) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map_outlined, size: 32),
            const SizedBox(height: 8),
            Text(session.venueName, style: Theme.of(context).textTheme.titleSmall),
            Text(venue.toString(), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(
              'Add GOOGLE_MAPS_API_KEY to show the live map.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 200,
        child: maps.GoogleMap(
          initialCameraPosition: maps.CameraPosition(
            target: maps.LatLng(venue.latitude, venue.longitude),
            zoom: 15,
          ),
          markers: {
            maps.Marker(
              markerId: const maps.MarkerId('venue'),
              position: maps.LatLng(venue.latitude, venue.longitude),
              infoWindow: maps.InfoWindow(title: session.venueName),
            ),
          },
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
        ),
      ),
    );
  }
}

/// Small value object so the widget logic stays testable without Maps types.
class LatLngPoint {
  const LatLngPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  String toString() =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
}
