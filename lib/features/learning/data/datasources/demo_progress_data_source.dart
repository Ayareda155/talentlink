import 'dart:async';

import '../../../auth/data/datasources/demo_store.dart';
import '../../domain/entities/learning_module.dart';
import '../models/module_progress_model.dart';
import 'progress_data_source.dart';

/// Demo progress, scoped per learner so a brand-new account starts empty and
/// never inherits another account's completed modules. Kept in [DemoStore] so
/// a page refresh does not wipe it either.
class DemoProgressDataSource implements ProgressDataSource {
  DemoProgressDataSource({DemoStore? store}) : _store = store;

  final DemoStore? _store;
  final Map<String, Map<String, ModuleProgress>> _byUser = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Map<String, ModuleProgress> _stateFor(String userId) {
    return _byUser.putIfAbsent(userId, () {
      final saved = _store?.progress(userId) ?? const <String, String>{};
      return saved.map(
        (moduleId, iso) => MapEntry(
          moduleId,
          ModuleProgressModel(
            moduleId: moduleId,
            completed: true,
            completedAt: DateTime.tryParse(iso),
          ).toEntity(),
        ),
      );
    });
  }

  @override
  Stream<List<ModuleProgress>> watch(String userId) async* {
    yield _stateFor(userId).values.toList();
    yield* _changes.stream.map((_) => _stateFor(userId).values.toList());
  }

  @override
  Future<void> markComplete(String userId, String moduleId, DateTime at) async {
    _stateFor(userId)[moduleId] = ModuleProgressModel(
      moduleId: moduleId,
      completed: true,
      completedAt: at,
    ).toEntity();
    final store = _store;
    if (store != null) {
      await store.saveProgress(
        userId,
        _stateFor(userId).map(
          (key, value) => MapEntry(
            key,
            value.completedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
          ),
        ),
      );
    }
    _changes.add(null);
  }
}
