import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../check_in/presentation/pages/check_in_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../domain/entities/cohort_session.dart';
import '../../domain/entities/learning_module.dart';
import '../bloc/learning_bloc.dart';
import '../bloc/learning_event.dart';
import '../bloc/learning_state.dart';
import '../widgets/event_card.dart';
import '../widgets/module_tile.dart';
import '../widgets/progress_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.user});

  final AppUser user;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    context.read<LearningBloc>().add(LearningStarted(widget.user.id));
  }

  void _openCheckIn(CohortSession session) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckInPage(
          session: session,
          userId: widget.user.id,
          alreadyCheckedIn: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthBloc>().add(const AuthSignOutRequested()),
          ),
        ],
      ),
      body: BlocBuilder<LearningBloc, LearningState>(
        builder: (context, state) {
          return switch (_index) {
            0 => _LearningTab(state: state),
            1 => _EventsTab(state: state, onCheckIn: _openCheckIn),
            _ => ProfilePage(user: widget.user),
          };
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Learning'),
          NavigationDestination(icon: Icon(Icons.event_available_outlined), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  static const _titles = ['My learning', 'Cohort events', 'Profile'];
}

class _LearningTab extends StatelessWidget {
  const _LearningTab({required this.state});

  final LearningState state;

  @override
  Widget build(BuildContext context) {
    if (state.status == LearningStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == LearningStatus.error) {
      return Center(child: Text(state.errorMessage ?? 'Could not load your modules.'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProgressHeader(
          completed: state.completedCount,
          total: state.modules.length,
          progress: state.progress,
        ),
        const SizedBox(height: 16),
        ...state.modules.map(
          (LearningModule module) => ModuleTile(
            module: module,
            completed: state.completedIds.contains(module.id),
            onComplete: () => context
                .read<LearningBloc>()
                .add(LearningModuleToggled(module.id)),
          ),
        ),
      ],
    );
  }
}

class _EventsTab extends StatelessWidget {
  const _EventsTab({required this.state, required this.onCheckIn});

  final LearningState state;
  final void Function(CohortSession) onCheckIn;

  @override
  Widget build(BuildContext context) {
    if (state.sessions.isEmpty) {
      return const Center(child: Text('No cohort sessions are scheduled yet.'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: state.sessions
          .map((session) => EventCard(session: session, onCheckIn: () => onCheckIn(session)))
          .toList(),
    );
  }
}
