import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/cozy_colors.dart';
import '../../../../app/theme/cozy_text.dart';
import '../../../../app/ui/cozy_button.dart';
import '../../../../app/ui/cozy_header.dart';
import '../../../../app/ui/scene_scaffold.dart';
import '../../../../core/errors/result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../controllers/auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});
  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isSignUp = false;
  bool _submitting = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _message = 'Enter an email and password.');
      return;
    }
    setState(() {
      _submitting = true;
      _message = null;
    });
    final auth = ref.read(authControllerProvider.notifier);
    if (_isSignUp) {
      final result = await auth.signUp(email: email, password: password);
      if (!mounted) return;
      setState(() => _submitting = false);
      switch (result) {
        case Ok(value: AuthSignedIn()):
          context.pop();
        case Ok(value: AuthEmailConfirmationRequired()):
          setState(
            () => _message = 'Check your email to confirm your account.',
          );
        case Err(:final failure):
          setState(() => _message = failure.message);
      }
    } else {
      final result = await auth.signIn(email: email, password: password);
      if (!mounted) return;
      setState(() => _submitting = false);
      switch (result) {
        case Ok():
          context.pop();
        case Err(:final failure):
          setState(() => _message = failure.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    final action = _isSignUp ? 'Sign Up' : 'Sign In';
    return CozyScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CozyHeader(title: action, onBack: () => context.pop()),
            const SizedBox(height: 32),
            TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            if (_message != null) ...[
              const SizedBox(height: 12),
              Text(
                _message!,
                style: CozyText.body.copyWith(color: colors.danger),
              ),
            ],
            const SizedBox(height: 24),
            CozyButton(label: action, busy: _submitting, onPressed: _submit),
            const SizedBox(height: 12),
            CozyButton(
              label: _isSignUp
                  ? 'Already have an account? Sign In'
                  : "Don't have an account? Sign Up",
              variant: CozyButtonVariant.secondary,
              minHeight: 56,
              onPressed: _submitting
                  ? null
                  : () => setState(() => _isSignUp = !_isSignUp),
            ),
          ],
        ),
      ),
    );
  }
}
