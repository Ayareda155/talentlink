import 'package:equatable/equatable.dart';

import '../../domain/entities/check_in.dart';

enum CheckInStatus { idle, locating, done, error }

class CheckInState extends Equatable {
  const CheckInState({this.status = CheckInStatus.idle, this.decision, this.errorMessage});

  final CheckInStatus status;
  final CheckInDecision? decision;
  final String? errorMessage;

  bool get busy => status == CheckInStatus.locating;

  @override
  List<Object?> get props => [status, decision, errorMessage];
}
