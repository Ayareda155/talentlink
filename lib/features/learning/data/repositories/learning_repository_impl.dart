import '../../domain/entities/cohort_session.dart';
import '../../domain/entities/learning_module.dart';
import '../../domain/repositories/learning_repository.dart';
import '../datasources/catalogue_data_source.dart';
import '../datasources/progress_data_source.dart';

class LearningRepositoryImpl implements LearningRepository {
  LearningRepositoryImpl(this._catalogue, this._progress);

  final CatalogueDataSource _catalogue;
  final ProgressDataSource _progress;

  @override
  Future<List<CohortSession>> sessions() async => (await _catalogue.load()).sessions;

  @override
  Future<List<LearningModule>> modules() async => (await _catalogue.load()).modules;

  @override
  Stream<List<ModuleProgress>> watchProgress(String userId) => _progress.watch(userId);

  @override
  Future<void> completeModule(String userId, String moduleId) =>
      _progress.markComplete(userId, moduleId, DateTime.now());
}
