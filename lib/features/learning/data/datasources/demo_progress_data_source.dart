import 'dart:async';

import '../../domain/entities/learning_module.dart';
import '../models/module_progress_model.dart';
import 'progress_data_source.dart';

/// In-memory progress used in demo mode. Seeded with two completed modules so
/// the dashboard shows a realistic starting point.
class DemoProgressDataSource implements ProgressDataSource {
  DemoProgressDataSource() {
    _seed();
  }

  final StreamController<List<ModuleProgress>> _controller =
      StreamController<List<ModuleProgress>>.broadcast();
  final Map<String, ModuleProgress> _state = {};

  void _seed() {
    final seeded = ['mod-01', 'mod-02'];
    for (final id in seeded) {
      _state[id] = ModuleProgressModel(
        moduleId: id,
        completed: true,
        completedAt: DateTime.now().subtract(const Duration(days: 3)),
      ).toEntity();
    }
  }

  @override
  Stream<List<ModuleProgress>> watch(String userId) async* {
    yield _state.values.toList();
    yield* _controller.stream;
  }

  @override
  Future<void> markComplete(String userId, String moduleId, DateTime at) async {
    _state[moduleId] = ModuleProgressModel(
      moduleId: moduleId,
      completed: true,
      completedAt: at,
    ).toEntity();
    _controller.add(_state.values.toList());
  }
}
