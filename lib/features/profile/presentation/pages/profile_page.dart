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
    final path = camera
        ? await service.pickFromCamera()
        : await service.pickFromGallery();
    if (path == null || !context.mounted) return;
    context.read<AuthBloc>().add(AuthProfilePhotoChanged(path));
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
              photoPath: current.photoUrl,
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
                subtitle: Text(
                  state.canUseBiometrics
                      ? 'Enabled on this device for faster return visits.'
                      : 'Set up Face ID or fingerprint in your device settings to use this.',
                ),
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
