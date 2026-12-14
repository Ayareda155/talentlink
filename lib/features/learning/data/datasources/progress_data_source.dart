import '../../domain/entities/learning_module.dart';

abstract interface class ProgressDataSource {
  Stream<List<ModuleProgress>> watch(String userId);

  Future<void> markComplete(String userId, String moduleId, DateTime at);
}
