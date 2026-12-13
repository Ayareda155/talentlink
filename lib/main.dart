import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/demo_learning_repository.dart';
import 'domain/learning.dart';
import 'presentation/learning_cubit.dart';

void main() => runApp(const TalentLink());

class TalentLink extends StatelessWidget {
  const TalentLink({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TalentLink',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xff217267)),
    home: RepositoryProvider(
      create: (_) => DemoLearningRepository(),
      dispose: (r) => r.close(),
      child: BlocProvider(
        create: (c) => LearningCubit(
          c.read<DemoLearningRepository>(),
          const CheckInPolicy(radiusMeters: 150),
          DateTime.now,
        )..start(),
        child: const LearningPage(),
      ),
    ),
  );
}

class LearningPage extends StatelessWidget {
  const LearningPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('TalentLink | Demo')),
    body: BlocBuilder<LearningCubit, LearningState>(
      builder: (context, state) {
        final cubit = context.read<LearningCubit>();
        if (state.loading)
          return const Center(child: CircularProgressIndicator());
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Your learning',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            const Text(
              'Local demo with fictional data. No sign-in, device location, or Firebase connection.',
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                title: const Text('Warehouse safety basics'),
                subtitle: Text(
                  state.completed.contains('safety')
                      ? 'Completed'
                      : 'Assigned module',
                ),
                trailing: FilledButton.tonal(
                  onPressed: state.completed.contains('safety')
                      ? null
                      : () => cubit.complete('safety'),
                  child: const Text('Mark complete'),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Upcoming cohorts',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final cohort in state.cohorts)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cohort.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(cohort.venue),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () => cubit.checkIn(
                              cohort,
                              latitude: cohort.latitude,
                              longitude: cohort.longitude,
                            ),
                            child: const Text('Simulate on-site check-in'),
                          ),
                          OutlinedButton(
                            onPressed: () => cubit.checkIn(
                              cohort,
                              latitude: cohort.latitude + 0.02,
                              longitude: cohort.longitude,
                            ),
                            child: const Text('Simulate off-site'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            if (state.message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(state.message),
              ),
          ],
        );
      },
    ),
  );
}
