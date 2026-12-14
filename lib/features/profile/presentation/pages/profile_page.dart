import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../data/avatar_picker_service.dart';
import '../widgets/avatar_picker.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.user});

  final AppUser user;

  Future<void> _pick(BuildContext context, {required bool camera}) async {
    final service = getIt<AvatarPickerService>();
    final bloc = context.read<AuthBloc>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = camera
          ? await service.pickFromCamera()
          : await service.pickFromGallery();
      if (picked == null) return;
      bloc.add(AuthProfilePhotoChanged(picked.bytes));
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'We could not open your camera or photos here. Try the other '
              'button, or allow photo access in your settings.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final current = state.user ?? user;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            AvatarPicker(
              name: current.firstName,
              photoBytes: current.photoBytes,
              onPickGallery: () => _pick(context, camera: false),
              onPickCamera: () => _pick(context, camera: true),
            ),
            const SizedBox(height: 16),
            Text(
              current.displayName ?? current.firstName,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            Text(
              current.email,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (state.errorMessage != null) ...[
              ErrorBanner(message: state.errorMessage!),
              const SizedBox(height: 16),
            ],
            Card(
              child: ListTile(
                leading: const Icon(Icons.fingerprint),
                title: const Text('Biometric sign-in'),
                subtitle: Text(state.biometrics.message),
              ),
            ),
            const SizedBox(height: 12),
            const Card(
              child: ListTile(
                leading: Icon(Icons.cloud_outlined),
                title: Text('Data source'),
                subtitle: Text(
                  'Profile, progress and check-ins are stored in Firestore when a '
                  'Firebase project is configured, otherwise in the on-device demo store.',
                ),
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => context.read<AuthBloc>().add(const AuthSignOutRequested()),
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ],
        );
      },
    );
  }
}
