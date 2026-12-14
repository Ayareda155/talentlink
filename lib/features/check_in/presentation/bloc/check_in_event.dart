import 'package:equatable/equatable.dart';

import '../../../learning/domain/entities/cohort_session.dart';

sealed class CheckInEvent extends Equatable {
  const CheckInEvent();

  @override
  List<Object?> get props => [];
}

class CheckInRequested extends CheckInEvent {
  const CheckInRequested({required this.userId, required this.session, required this.alreadyCheckedIn});

  final String userId;
  final CohortSession session;
  final bool alreadyCheckedIn;

  @override
  List<Object?> get props => [userId, session, alreadyCheckedIn];
}

class CheckInReset extends CheckInEvent {
  const CheckInReset();
}
