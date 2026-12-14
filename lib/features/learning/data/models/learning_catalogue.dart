import '../../domain/entities/cohort_session.dart';
import '../../domain/entities/learning_module.dart';
import 'cohort_session_model.dart';

class LearningCatalogue {
  const LearningCatalogue({required this.sessions, required this.modules});

  final List<CohortSession> sessions;
  final List<LearningModule> modules;

  static LearningCatalogue fromJson(
    Map<String, dynamic> sessionsJson,
    Map<String, dynamic> modulesJson,
  ) {
    final sessions = (sessionsJson['cohorts'] as List<dynamic>)
        .map((item) => CohortSessionModel.fromJson(item as Map<String, dynamic>).toEntity())
        .toList();
    final modules = (modulesJson['modules'] as List<dynamic>).map((item) {
      final map = item as Map<String, dynamic>;
      return LearningModule(
        id: map['id'] as String,
        title: map['title'] as String,
        summary: map['summary'] as String,
        minutes: (map['minutes'] as num).toInt(),
      );
    }).toList();
    return LearningCatalogue(sessions: sessions, modules: modules);
  }
}
