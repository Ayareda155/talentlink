import 'package:equatable/equatable.dart';

class LearningModule extends Equatable {
  const LearningModule({
    required this.id,
    required this.title,
    required this.summary,
    required this.minutes,
  });

  final String id;
  final String title;
  final String summary;
  final int minutes;

  @override
  List<Object?> get props => [id, title, summary, minutes];
}

class ModuleProgress extends Equatable {
  const ModuleProgress({
    required this.moduleId,
    required this.completed,
    this.completedAt,
  });

  final String moduleId;
  final bool completed;
  final DateTime? completedAt;

  @override
  List<Object?> get props => [moduleId, completed, completedAt];
}
