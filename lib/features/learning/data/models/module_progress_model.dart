import '../../domain/entities/learning_module.dart';

class ModuleProgressModel {
  const ModuleProgressModel({
    required this.moduleId,
    required this.completed,
    this.completedAt,
  });

  final String moduleId;
  final bool completed;
  final DateTime? completedAt;

  factory ModuleProgressModel.fromJson(Map<String, dynamic> json) =>
      ModuleProgressModel(
        moduleId: json['module_id'] as String,
        completed: (json['completed'] as bool?) ?? false,
        completedAt: json['completed_at'] == null
            ? null
            : DateTime.parse(json['completed_at'] as String),
      );

  factory ModuleProgressModel.fromEntity(ModuleProgress progress) =>
      ModuleProgressModel(
        moduleId: progress.moduleId,
        completed: progress.completed,
        completedAt: progress.completedAt,
      );

  Map<String, dynamic> toJson() => {
        'module_id': moduleId,
        'completed': completed,
        'completed_at': completedAt?.toIso8601String(),
      };

  ModuleProgress toEntity() => ModuleProgress(
        moduleId: moduleId,
        completed: completed,
        completedAt: completedAt,
      );
}
