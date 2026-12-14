import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/learning_module.dart';
import '../models/module_progress_model.dart';
import 'progress_data_source.dart';

/// Progress lives in `users/{uid}/module_progress/{moduleId}` so a listener
/// gives real-time updates across devices.
class FirestoreProgressDataSource implements ProgressDataSource {
  FirestoreProgressDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _progress(String userId) =>
      _firestore.collection('users').doc(userId).collection('module_progress');

  @override
  Stream<List<ModuleProgress>> watch(String userId) {
    return _progress(userId).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ModuleProgressModel.fromJson(doc.data()).toEntity())
          .toList();
    }).handleError((Object error) {
      throw Failure.network();
    });
  }

  @override
  Future<void> markComplete(String userId, String moduleId, DateTime at) async {
    try {
      await _progress(userId).doc(moduleId).set(
            ModuleProgressModel(
              moduleId: moduleId,
              completed: true,
              completedAt: at,
            ).toJson(),
            SetOptions(merge: true),
          );
    } catch (_) {
      throw Failure.network();
    }
  }
}
