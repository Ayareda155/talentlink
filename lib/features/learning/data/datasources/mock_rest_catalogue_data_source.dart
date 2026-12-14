import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../../../core/error/failure.dart';
import '../models/learning_catalogue.dart';
import 'catalogue_data_source.dart';

/// Reads the bundled mock REST payloads. Swap for [HttpCatalogueDataSource]
/// when the real GlobalTech endpoint exists.
class MockRestCatalogueDataSource implements CatalogueDataSource {
  const MockRestCatalogueDataSource();

  @override
  Future<LearningCatalogue> load() async {
    try {
      final sessionsRaw = await rootBundle.loadString('assets/mock/cohorts.json');
      final modulesRaw = await rootBundle.loadString('assets/mock/modules.json');
      return LearningCatalogue.fromJson(
        jsonDecode(sessionsRaw) as Map<String, dynamic>,
        jsonDecode(modulesRaw) as Map<String, dynamic>,
      );
    } catch (_) {
      throw const Failure(FailureKind.notFound, 'The cohort catalogue could not be read.');
    }
  }
}
