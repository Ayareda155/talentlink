import '../models/learning_catalogue.dart';

abstract interface class CatalogueDataSource {
  /// Mirrors a REST call that returns the employer cohort catalogue plus the
  /// learning module list.
  Future<LearningCatalogue> load();
}
