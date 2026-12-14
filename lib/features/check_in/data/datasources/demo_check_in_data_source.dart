import 'dart:async';

import '../../domain/entities/check_in.dart';

/// In-memory check-in store for demo mode.
class DemoCheckInDataSource {
  final StreamController<List<CheckInRecord>> _controller =
      StreamController<List<CheckInRecord>>.broadcast();
  final List<CheckInRecord> _records = [];

  Future<void> save(CheckInRecord record) async {
    _records.add(record);
    _controller.add(List.of(_records));
  }

  Stream<List<CheckInRecord>> history(String userId) async* {
    yield _records.where((item) => item.userId == userId).toList();
    yield* _controller.stream.map(
      (items) => items.where((item) => item.userId == userId).toList(),
    );
  }
}
