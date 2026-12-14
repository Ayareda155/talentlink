import 'package:flutter/material.dart';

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
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(session.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('${session.venueName} · $_when'),
            Text('Trainer: ${session.trainer}', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  open ? Icons.lock_open : Icons.schedule,
                  size: 16,
                  color: open ? Colors.green.shade700 : Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    open ? 'Check-in is open' : 'Check-in opens 30 minutes before the session',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                FilledButton.tonal(
                  onPressed: onCheckIn,
                  child: const Text('Check in'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
