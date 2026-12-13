import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/learning.dart';

class LearningState {
  const LearningState({
    this.cohorts = const [],
    this.completed = const {},
    this.message = '',
    this.loading = true,
  });
  final List<Cohort> cohorts;
  final Set<String> completed;
  final String message;
  final bool loading;
}

class LearningCubit extends Cubit<LearningState> {
  LearningCubit(this.repository, this.policy, this.now)
    : super(const LearningState());
  final LearningRepository repository;
  final CheckInPolicy policy;
  final DateTime Function() now;
  StreamSubscription<Set<String>>? _subscription;
  Future<void> start() async {
    try {
      final rows = await repository.load();
      if (isClosed) return;
      emit(LearningState(cohorts: rows, loading: false));
      _subscription = repository.watchProgress().listen((p) {
        if (!isClosed)
          emit(
            LearningState(cohorts: state.cohorts, completed: p, loading: false),
          );
      });
    } catch (_) {
      if (!isClosed)
        emit(
          const LearningState(
            loading: false,
            message: 'Could not load cohorts.',
          ),
        );
    }
  }

  Future<void> complete(String module) => repository.markComplete(module);
  Future<void> checkIn(
    Cohort row, {
    required double latitude,
    required double longitude,
  }) async {
    final issue = policy.rejection(row, now(), latitude, longitude);
    if (issue != null) {
      _message(issue);
      return;
    }
    try {
      await repository.checkIn(row.id);
      _message('Demo check-in recorded on this device only.');
    } on StateError catch (e) {
      _message(e.message.toString());
    }
  }

  void _message(String m) {
    if (!isClosed)
      emit(
        LearningState(
          cohorts: state.cohorts,
          completed: state.completed,
          loading: false,
          message: m,
        ),
      );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
