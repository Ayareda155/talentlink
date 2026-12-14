import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/learning_module.dart';
import '../../domain/usecases/learning_usecases.dart';
import 'learning_event.dart';
import 'learning_state.dart';

class LearningBloc extends Bloc<LearningEvent, LearningState> {
  LearningBloc({
    required LoadCatalogue loadCatalogue,
    required WatchModuleProgress watchModuleProgress,
    required CompleteModule completeModule,
  })  : _loadCatalogue = loadCatalogue,
        _watchModuleProgress = watchModuleProgress,
        _completeModule = completeModule,
        super(const LearningState()) {
    on<LearningStarted>(_onStarted);
    on<LearningRefreshed>(_onRefreshed);
    on<LearningModuleToggled>(_onToggled);
    on<LearningProgressUpdated>(_onProgressUpdated);
  }

  final LoadCatalogue _loadCatalogue;
  final WatchModuleProgress _watchModuleProgress;
  final CompleteModule _completeModule;
  StreamSubscription<List<ModuleProgress>>? _progressSubscription;
  String? _userId;

  Future<void> _onStarted(LearningStarted event, Emitter<LearningState> emit) async {
    _userId = event.userId;
    emit(state.copyWith(status: LearningStatus.loading, clearError: true));
    await _load(emit);
    await _progressSubscription?.cancel();
    _progressSubscription = _watchModuleProgress(event.userId).listen(
      (progress) => add(LearningProgressUpdated(progress)),
    );
  }

  Future<void> _onRefreshed(LearningRefreshed event, Emitter<LearningState> emit) async {
    await _load(emit, keepModules: true);
  }

  Future<void> _load(Emitter<LearningState> emit, {bool keepModules = false}) async {
    try {
      final catalogue = await _loadCatalogue();
      emit(state.copyWith(
        status: LearningStatus.ready,
        modules: catalogue.modules,
        sessions: catalogue.sessions,
        clearError: true,
      ));
    } on Failure catch (failure) {
      emit(state.copyWith(
        status: keepModules ? LearningStatus.ready : LearningStatus.error,
        errorMessage: failure.message,
      ));
    }
  }

  void _onProgressUpdated(
    LearningProgressUpdated event,
    Emitter<LearningState> emit,
  ) {
    emit(state.copyWith(
      completedIds: event.progress
          .where((item) => item.completed)
          .map((item) => item.moduleId)
          .toSet(),
    ));
  }

  Future<void> _onToggled(
    LearningModuleToggled event,
    Emitter<LearningState> emit,
  ) async {
    final userId = _userId;
    if (userId == null) return;
    if (state.completedIds.contains(event.moduleId)) return;
    await _completeModule(userId, event.moduleId);
  }

  @override
  Future<void> close() async {
    await _progressSubscription?.cancel();
    return super.close();
  }
}
