import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../learning/domain/entities/cohort_session.dart';
import '../../domain/services/check_in_policy.dart';
import '../../domain/usecases/check_in_to_session.dart';
import '../bloc/check_in_bloc.dart';
import '../bloc/check_in_event.dart';
import '../bloc/check_in_state.dart';
import '../widgets/venue_map_preview.dart';

class CheckInPage extends StatelessWidget {
  const CheckInPage({
    super.key,
    required this.session,
    required this.userId,
    required this.alreadyCheckedIn,
  });

  final CohortSession session;
  final String userId;
  final bool alreadyCheckedIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final opensAt = session.startsAt.subtract(AppConfig.checkInOpensBefore);
    return BlocProvider(
      create: (context) => CheckInBloc(
        getIt<CheckInToSession>(),
      )..add(
          CheckInRequested(
            userId: userId,
            session: session,
            alreadyCheckedIn: alreadyCheckedIn,
          ),
        ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Venue check-in')),
        body: BlocBuilder<CheckInBloc, CheckInState>(
          builder: (context, state) {
            final checkedIn = alreadyCheckedIn || (state.decision?.allowed ?? false);
            final userPosition = state.fix?.coordinate;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(session.title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('${session.venueName} · ${session.trainer}',
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  'Check-in window: ${CheckInPolicy.clock(opensAt)} to '
                  '${CheckInPolicy.clock(session.startsAt.add(AppConfig.checkInClosesAfter))}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                VenueMapPreview(session: session, userPosition: userPosition),
                if (state.fix?.approximate ?? false) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 16, color: theme.colorScheme.outline),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.fix?.note ??
                              'This is an approximate position, not your GPS fix.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                _StatusCard(state: state, radius: session.radiusMeters),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: checkedIn ? 'Checked in' : 'Check in here',
                  busy: state.busy,
                  onPressed: checkedIn
                      ? null
                      : () => context.read<CheckInBloc>().add(
                            CheckInRequested(
                              userId: userId,
                              session: session,
                              alreadyCheckedIn: false,
                            ),
                          ),
                ),
                const SizedBox(height: 12),
                Text(
                  'TalentLink compares your GPS position with the venue radius. '
                  'If location is off, the app explains how to enable it instead of failing silently.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state, required this.radius});

  final CheckInState state;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final decision = state.decision;
    final (IconData icon, Color color, String text) = switch (state.status) {
      CheckInStatus.locating => (Icons.my_location, colors.primary, 'Reading your position…'),
      CheckInStatus.error => (Icons.error_outline, colors.error, state.errorMessage ?? 'Check-in failed.'),
      CheckInStatus.done when decision != null => (
          decision.allowed ? Icons.check_circle : Icons.info_outline,
          decision.allowed ? Colors.green.shade700 : colors.error,
          decision.allowed
              ? 'Checked in ${decision.distanceMeters.round()} m from the venue.'
              : decision.message,
        ),
      _ => (Icons.place_outlined, colors.primary, 'We will verify you are within ${radius.round()} m of the venue.'),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(color: color))),
        ],
      ),
    );
  }
}
