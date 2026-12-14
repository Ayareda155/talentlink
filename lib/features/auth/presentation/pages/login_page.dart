import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<AuthBloc>();
    if (_isSignUp) {
      bloc.add(AuthSignUpSubmitted(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      ));
      return;
    }
    bloc.add(AuthSignInSubmitted(
      _emailController.text.trim(),
      _passwordController.text,
    ));
  }

  void _toggleMode() {
    setState(() => _isSignUp = !_isSignUp);
    context.read<AuthBloc>().add(const AuthErrorDismissed());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final theme = Theme.of(context);
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(Icons.school_outlined, size: 56, color: theme.colorScheme.primary),
                        const SizedBox(height: 16),
                        Text('TalentLink', style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 6),
                        Text(
                          _isSignUp
                              ? 'Create your GlobalTech learning account'
                              : 'Your GlobalTech learning hub',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 28),
                        if (state.errorMessage != null) ...[
                          ErrorBanner(
                            message: state.errorMessage!,
                            onDismiss: () => context
                                .read<AuthBloc>()
                                .add(const AuthErrorDismissed()),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (_isSignUp) ...[
                          AppTextField(
                            label: 'Full name',
                            controller: _nameController,
                            validator: Validators.fullName,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            prefixIcon: Icons.person_outline,
                          ),
                          const SizedBox(height: 14),
                        ],
                        AppTextField(
                          label: 'Work email',
                          controller: _emailController,
                          validator: Validators.email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.username],
                          prefixIcon: Icons.alternate_email,
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          label: 'Password',
                          controller: _passwordController,
                          validator: Validators.password,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          prefixIcon: Icons.lock_outline,
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: 22),
                        PrimaryButton(
                          label: _isSignUp ? 'Create account' : 'Sign in',
                          busy: state.isBusy,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: state.isBusy ? null : _toggleMode,
                          child: Text(
                            _isSignUp
                                ? 'I already have an account'
                                : 'New here? Create an account',
                          ),
                        ),
                        if (!_isSignUp && state.biometrics.isAvailable) ...[
                          const SizedBox(height: 4),
                          OutlinedButton.icon(
                            onPressed: state.isBusy
                                ? null
                                : () => context
                                    .read<AuthBloc>()
                                    .add(const AuthBiometricRequested()),
                            icon: const Icon(Icons.fingerprint),
                            label: const Text('Use Face ID or fingerprint'),
                          ),
                        ] else ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.fingerprint,
                                size: 18,
                                color: theme.colorScheme.outline,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state.biometrics.message,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 24),
                        Text(
                          AppConfig.useFirebase
                              ? 'Connected to the GlobalTech Firebase project.'
                              : 'Demo mode: no Firebase project configured. Use aya@globaltech.example with Talent123, or create your own account.',
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
