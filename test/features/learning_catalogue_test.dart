import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talentlink/features/learning/data/models/learning_catalogue.dart';
import 'package:talentlink/features/learning/data/models/module_progress_model.dart';

void main() {
  test('maps the mock REST payload into typed domain objects', () async {
    final sessions = jsonDecode(await File('assets/mock/cohorts.json').readAsString())
        as Map<String, dynamic>;
    final modules = jsonDecode(await File('assets/mock/modules.json').readAsString())
        as Map<String, dynamic>;

    final catalogue = LearningCatalogue.fromJson(sessions, modules);

    expect(catalogue.sessions, hasLength(3));
    expect(catalogue.modules, hasLength(5));
    final first = catalogue.sessions.first;
    expect(first.id, 'cohort-cairo-01');
    expect(first.location.latitude, closeTo(29.9603, 0.0001));
    expect(first.radiusMeters, 150);
    expect(first.startsAt.year, 2026);
  });

  test('module progress round-trips through JSON', () {
    final model = ModuleProgressModel(
      moduleId: 'mod-03',
      completed: true,
      completedAt: DateTime.utc(2026, 12, 14, 9),
    );
    final restored = ModuleProgressModel.fromJson(model.toJson());
    expect(restored.moduleId, 'mod-03');
    expect(restored.completed, isTrue);
    expect(restored.completedAt, DateTime.utc(2026, 12, 14, 9));
  });
}
