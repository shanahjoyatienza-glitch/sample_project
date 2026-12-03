import 'dart:async';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _loading = false;
  String? _error;
  Timer? _lockTimer;

  @override
  void initState() {
    super.initState();
    if (AuthService.instance.isLocked) {
      _startLockTimer();
    }
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _startLockTimer() {
    _lockTimer?.cancel();
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (!AuthService.instance.isLocked) {
        timer.cancel();
      }
      setState(() {});
    });
  }

  String _clock(Duration duration) {
    final int seconds = duration.inSeconds.clamp(0, 9999);
    final String mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final String ss = (seconds % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  Future<void> _submit() async {
    if (_loading || AuthService.instance.isLocked) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final AuthResult result = await AuthService.instance.signIn(
      _email.text,
      _password.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result.isSuccess) {
      Navigator.of(context)
          .pushReplacementNamed('/home', arguments: _email.text);
      return;
    }

    setState(() => _error = result.message);
    if (result.status == AuthStatus.locked) {
      _startLockTimer();
      setState(() {});
    }
  }

  Future<void> _showForgotPassword() async {
    final TextEditingController email = TextEditingController(
      text: _email.text,
    );
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Reset your password',
          style: TextStyle(color: AppColors.text),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your account email. If it exists, a reset code will be sent.',
              style: TextStyle(color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: email,
              style: const TextStyle(color: AppColors.text),
              decoration: const InputDecoration(hintText: 'you@csucc.edu.ph'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'If the account exists, a reset code was sent.',
                  ),
                ),
              );
            },
            child: const Text('Send reset code'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool locked = AuthService.instance.isLocked;

    return AuthLayout(
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome back',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sign in to discover and reserve campus events.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 18),
              _LockBanner(message: _error!, locked: locked),
            ],
            if (locked) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Try again in ${_clock(AuthService.instance.lockRemaining)}',
                    style: const TextStyle(
                      color: AppColors.warning,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 22),
            AppTextField(
              label: 'Email or username',
              controller: _email,
              hint: 'you@csucc.edu.ph',
              required: true,
              prefixIcon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !locked,
              validator: (value) {
                final String v = (value ?? '').trim();
                if (v.isEmpty) return 'Enter your email or username.';
                return null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password',
              controller: _password,
              hint: 'Enter your password',
              required: true,
              obscure: true,
              prefixIcon: Icons.lock_outline_rounded,
              textInputAction: TextInputAction.done,
              enabled: !locked,
              validator: (value) {
                if ((value ?? '').isEmpty) return 'Enter your password.';
                if ((value ?? '').length < 8) {
                  return 'Password must be at least 8 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: AppColors.dim,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Demo: ${AuthService.demoEmail} / ${AuthService.demoPassword}',
                    style: const TextStyle(color: AppColors.dim, fontSize: 11),
                  ),
                ),
                TextButton(
                  onPressed: locked ? null : _showForgotPassword,
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AppButton(
              label: locked
                  ? 'Locked for ${_clock(AuthService.instance.lockRemaining)}'
                  : 'Sign in',
              icon: locked
                  ? Icons.lock_clock_rounded
                  : Icons.arrow_forward_rounded,
              loading: _loading,
              onPressed: locked ? null : _submit,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'New to Eventra? ',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                TextButton(
                  onPressed: locked
                      ? null
                      : () => Navigator.of(context).pushNamed('/register'),
                  child: const Text(
                    'Create an account',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'By signing in you agree to the campus data privacy notice. '
              'This UI is a demo; the real lockout and OTP checks belong on the server.',
              style: TextStyle(
                color: AppColors.dim,
                fontSize: 10.5,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LockBanner extends StatelessWidget {
  const _LockBanner({required this.message, required this.locked});

  final String message;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final Color color = locked ? AppColors.warning : AppColors.danger;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            locked ? Icons.lock_clock_rounded : Icons.error_outline_rounded,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontSize: 12.5, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
