import 'package:equatable/equatable.dart';

import '../../domain/entities/cohort_session.dart';
import '../../domain/entities/learning_module.dart';

enum LearningStatus { initial, loading, ready, error }

class LearningState extends Equatable {
  const LearningState({
    this.status = LearningStatus.initial,
    this.modules = const [],
    this.sessions = const [],
    this.completedIds = const {},
    this.errorMessage,
  });

  final LearningStatus status;
  final List<LearningModule> modules;
  final List<CohortSession> sessions;
  final Set<String> completedIds;
  final String? errorMessage;

  int get completedCount => completedIds.length;

  double get progress => modules.isEmpty ? 0 : completedIds.length / modules.length;

  LearningState copyWith({
    LearningStatus? status,
    List<LearningModule>? modules,
    List<CohortSession>? sessions,
    Set<String>? completedIds,
    String? errorMessage,
    bool clearError = false,
  }) =>
      LearningState(
        status: status ?? this.status,
        modules: modules ?? this.modules,
        sessions: sessions ?? this.sessions,
        completedIds: completedIds ?? this.completedIds,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, modules, sessions, completedIds, errorMessage];
}
