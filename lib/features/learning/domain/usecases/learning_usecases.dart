import '../entities/cohort_session.dart';
import '../entities/learning_module.dart';
import '../repositories/learning_repository.dart';

class LoadCatalogue {
  const LoadCatalogue(this._repository);

  final LearningRepository _repository;

  Future<({List<CohortSession> sessions, List<LearningModule> modules})> call() async {
    final sessions = await _repository.sessions();
    final modules = await _repository.modules();
    return (sessions: sessions, modules: modules);
  }
}

class WatchModuleProgress {
  const WatchModuleProgress(this._repository);

  final LearningRepository _repository;

  Stream<List<ModuleProgress>> call(String userId) =>
      _repository.watchProgress(userId);
}

class CompleteModule {
  const CompleteModule(this._repository);

  final LearningRepository _repository;

  Future<void> call(String userId, String moduleId) =>
      _repository.completeModule(userId, moduleId);
}
