import '../entities/cohort_session.dart';
import '../entities/learning_module.dart';

abstract interface class LearningRepository {
  Future<List<CohortSession>> sessions();

  Future<List<LearningModule>> modules();

  Stream<List<ModuleProgress>> watchProgress(String userId);

  Future<void> completeModule(String userId, String moduleId);
}
