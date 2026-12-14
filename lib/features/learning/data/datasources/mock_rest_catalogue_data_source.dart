import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../../../core/error/failure.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/cohort_session.dart';
import '../models/learning_catalogue.dart';
import 'catalogue_data_source.dart';

/// Reads the bundled mock REST payloads. Swap for [HttpCatalogueDataSource]
/// when the real GlobalTech endpoint exists.
///
/// A "demo check-in" session is added in front of the catalogue with a start
/// time a few minutes from now, so the GPS check-in flow is always open for
/// testing instead of waiting for a real cohort day.
class MockRestCatalogueDataSource implements CatalogueDataSource {
  const MockRestCatalogueDataSource();

  @override
  Future<LearningCatalogue> load() async {
    try {
      final sessionsRaw = await rootBundle.loadString('assets/mock/cohorts.json');
      final modulesRaw = await rootBundle.loadString('assets/mock/modules.json');
      final catalogue = LearningCatalogue.fromJson(
        jsonDecode(sessionsRaw) as Map<String, dynamic>,
        jsonDecode(modulesRaw) as Map<String, dynamic>,
      );
      return LearningCatalogue(
        sessions: [demoSession(DateTime.now()), ...catalogue.sessions],
        modules: catalogue.modules,
      );
    } catch (_) {
      throw const Failure(FailureKind.notFound, 'The cohort catalogue could not be read.');
    }
  }

  /// The always-open test session. It starts in [lead] and sits on the demo
  /// position, so check-in is accepted as soon as the button is tapped.
  static CohortSession demoSession(DateTime now, {Duration lead = const Duration(minutes: 5)}) {
    final startsAt = now.add(lead);
    return CohortSession(
      id: 'cohort-demo-now',
      title: 'Demo check-in: try it now',
      trainer: 'GlobalTech demo desk',
      venueName: 'GlobalTech Cairo Hub, Maadi',
      location: const GeoCoordinate(29.9603, 31.2569),
      startsAt: startsAt,
      endsAt: startsAt.add(const Duration(hours: 1)),
      radiusMeters: 150,
    );
  }
}
