import 'package:equatable/equatable.dart';

import '../../domain/entities/learning_module.dart';

sealed class LearningEvent extends Equatable {
  const LearningEvent();

  @override
  List<Object?> get props => [];
}

class LearningStarted extends LearningEvent {
  const LearningStarted(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

class LearningModuleToggled extends LearningEvent {
  const LearningModuleToggled(this.moduleId);

  final String moduleId;

  @override
  List<Object?> get props => [moduleId];
}

class LearningRefreshed extends LearningEvent {
  const LearningRefreshed();
}

class LearningProgressUpdated extends LearningEvent {
  const LearningProgressUpdated(this.progress);

  final List<ModuleProgress> progress;

  @override
  List<Object?> get props => [progress];
}
