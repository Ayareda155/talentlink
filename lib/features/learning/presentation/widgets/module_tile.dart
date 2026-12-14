import 'package:flutter/material.dart';

import '../../domain/entities/learning_module.dart';

class ModuleTile extends StatelessWidget {
  const ModuleTile({
    super.key,
    required this.module,
    required this.completed,
    required this.onComplete,
  });

  final LearningModule module;
  final bool completed;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: completed
              ? Colors.green.shade100
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Icon(completed ? Icons.check : Icons.play_arrow_outlined),
        ),
        title: Text(module.title),
        subtitle: Text('${module.summary}\n${module.minutes} min'),
        isThreeLine: true,
        trailing: completed
            ? const Text('Done')
            : TextButton(onPressed: onComplete, child: const Text('Complete')),
      ),
    );
  }
}
