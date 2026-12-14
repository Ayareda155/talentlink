import 'package:equatable/equatable.dart';

import '../../domain/entities/check_in.dart';
import '../../domain/entities/location_fix.dart';

enum CheckInStatus { idle, locating, done, error }

class CheckInState extends Equatable {
  const CheckInState({
    this.status = CheckInStatus.idle,
    this.decision,
    this.fix,
    this.errorMessage,
  });

  final CheckInStatus status;
  final CheckInDecision? decision;
  final LocationFix? fix;
  final String? errorMessage;

  bool get busy => status == CheckInStatus.locating;

  @override
  List<Object?> get props => [status, decision, fix, errorMessage];
}
