import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/learning/presentation/bloc/learning_bloc.dart';
import 'features/learning/presentation/pages/home_page.dart';

class TalentLinkApp extends StatelessWidget {
  const TalentLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => getIt<AuthBloc>()..add(const AuthStarted())),
        BlocProvider<LearningBloc>(create: (_) => getIt<LearningBloc>()),
      ],
      child: MaterialApp(
        title: 'TalentLink',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF1B5E9B),
          useMaterial3: true,
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          case AuthStatus.signedIn:
            final user = state.user;
            if (user == null) return const LoginPage();
            return HomePage(key: ValueKey(user.id), user: user);
          case AuthStatus.signedOut:
          case AuthStatus.signingIn:
            return const LoginPage();
        }
      },
    );
  }
}
