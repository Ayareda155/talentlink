import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/check_in_to_session.dart';
import 'check_in_event.dart';
import 'check_in_state.dart';

class CheckInBloc extends Bloc<CheckInEvent, CheckInState> {
  CheckInBloc(this._checkInToSession) : super(const CheckInState()) {
    on<CheckInRequested>(_onRequested);
    on<CheckInReset>((event, emit) => emit(const CheckInState()));
  }

  final CheckInToSession _checkInToSession;

  Future<void> _onRequested(CheckInRequested event, Emitter<CheckInState> emit) async {
    emit(const CheckInState(status: CheckInStatus.locating));
    try {
      final result = await _checkInToSession(
        userId: event.userId,
        session: event.session,
        alreadyCheckedIn: event.alreadyCheckedIn,
      );
      emit(CheckInState(
        status: CheckInStatus.done,
        decision: result.decision,
        fix: result.fix,
      ));
    } on Failure catch (failure) {
      emit(CheckInState(status: CheckInStatus.error, errorMessage: failure.message));
    } catch (_) {
      emit(const CheckInState(
        status: CheckInStatus.error,
        errorMessage: 'Check-in failed. Please try again.',
      ));
    }
  }
}
