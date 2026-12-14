import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../check_in/domain/services/check_in_policy.dart';
import '../../domain/entities/cohort_session.dart';

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.session, required this.onCheckIn});

  final CohortSession session;
  final VoidCallback onCheckIn;

  String get _when {
    final start = session.startsAt;
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hour = start.hour.toString().padLeft(2, '0');
    final minute = start.minute.toString().padLeft(2, '0');
    return '${start.day} ${months[start.month - 1]} · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final open = session.isOpen;
    final opensAt = session.startsAt.subtract(AppConfig.checkInOpensBefore);
    final closedAt = session.startsAt.add(AppConfig.checkInClosesAfter);
    final theme = Theme.of(context);
    final image = session.imageAsset;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image != null)
            SizedBox(
              height: 130,
              width: double.infinity,
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(
                  color: theme.colorScheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: Icon(Icons.event_outlined, color: theme.colorScheme.outline),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('${session.venueName} · $_when'),
                Text('Trainer: ${session.trainer}', style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      open ? Icons.lock_open : Icons.schedule,
                      size: 16,
                      color: open ? Colors.green.shade700 : theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        open
                            ? 'Check-in is open until ${CheckInPolicy.clock(closedAt)}'
                            : 'Check-in opens at ${CheckInPolicy.clock(opensAt)}, '
                                '${AppConfig.checkInOpensBefore.inMinutes} minutes before the session',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: open ? onCheckIn : null,
                      child: Text(open ? 'Check in' : 'Not open yet'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
