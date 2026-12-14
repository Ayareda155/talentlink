import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/app_config.dart';
import '../../../../core/error/failure.dart';
import '../models/learning_catalogue.dart';
import 'catalogue_data_source.dart';

/// Calls the real REST catalogue when GlobalTech publishes it.
class HttpCatalogueDataSource implements CatalogueDataSource {
  HttpCatalogueDataSource(this._client);

  final http.Client _client;

  @override
  Future<LearningCatalogue> load() async {
    try {
      final sessions = await _client.get(Uri.parse('${AppConfig.catalogBaseUrl}/api/cohorts'));
      final modules = await _client.get(Uri.parse('${AppConfig.catalogBaseUrl}/api/modules'));
      if (sessions.statusCode != 200 || modules.statusCode != 200) {
        throw Failure.network();
      }
      return LearningCatalogue.fromJson(
        jsonDecode(sessions.body) as Map<String, dynamic>,
        jsonDecode(modules.body) as Map<String, dynamic>,
      );
    } on Failure {
      rethrow;
    } catch (_) {
      throw Failure.network();
    }
  }
}
