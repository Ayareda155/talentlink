import 'dart:async';

import '../domain/learning.dart';

class DemoLearningRepository implements LearningRepository {
  final _updates = StreamController<Set<String>>.broadcast();
  final _modules = <String>{};
  final _checkIns = <String>{};
  @override
  Future<List<Cohort>> load() async {
    final now = DateTime.now();
    return [
      Cohort(
        'demo-cohort',
        'Warehouse safety workshop',
        'Demo Cairo campus',
        30.0444,
        31.2357,
        now.subtract(const Duration(hours: 1)),
        now.add(const Duration(hours: 1)),
      ),
    ];
  }

  @override
  Stream<Set<String>> watchProgress() async* {
    yield Set.unmodifiable(_modules);
    yield* _updates.stream;
  }

  @override
  Future<void> markComplete(String module) async {
    _modules.add(module);
    _updates.add(Set.unmodifiable(_modules));
  }

  @override
  Future<void> checkIn(String cohortId) async {
    if (!_checkIns.add(cohortId))
      throw StateError('Already checked in for this session.');
  }

  Future<void> close() => _updates.close();
}
