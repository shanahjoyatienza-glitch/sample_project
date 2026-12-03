import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _studentId = TextEditingController();
  final TextEditingController _organization = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  String? _program;
  String? _yearLevel;
  bool _consent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _studentId.dispose();
    _organization.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  int get _strength {
    final String value = _password.text;
    if (value.isEmpty) {
      return 0;
    }
    int score = 0;
    if (value.length >= 8) {
      score++;
    }
    if (value.length >= 12) {
      score++;
    }
    if (RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[a-z]').hasMatch(value)) {
      score++;
    }
    if (RegExp(r'[0-9]').hasMatch(value)) {
      score++;
    }
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
      score++;
    }
    return score.clamp(1, 4);
  }

  String get _strengthLabel {
    switch (_strength) {
      case 1:
        return 'Weak';
      case 2:
        return 'Medium';
      case 3:
        return 'Strong';
      case 4:
        return 'Very strong';
      default:
        return 'Enter a password';
    }
  }

  Color get _strengthColor {
    switch (_strength) {
      case 1:
        return AppColors.danger;
      case 2:
        return AppColors.warning;
      case 3:
        return AppColors.success;
      case 4:
        return const Color(0xFF22D3EE);
      default:
        return AppColors.dim;
    }
  }

  String? _validateName(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your full name.';
    if (v.length < 2) return 'Name must be at least 2 characters.';
    if (v.length > 60) return 'Name must be at most 60 characters.';
    if (!RegExp(r"^[A-Za-zÑñ.' -]+$").hasMatch(v)) {
      return 'Letters, spaces, periods and apostrophes only.';
    }
    if (v.contains('  ')) return 'Double spaces are not allowed.';
    return null;
  }

  String? _validateEmail(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your email address.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validateStudentId(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your student ID.';
    if (!RegExp(r'^\d{4}-\d{4}$').hasMatch(v)) {
      return 'Student ID must follow the format xxxx-xxxx.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return 'Enter a password.';
    if (v.length < 8) return 'Password must be at least 8 characters.';
    if (v.length > 64) return 'Password must be at most 64 characters.';
    if (_strength < 2) return 'Weak passwords cannot be submitted.';
    return null;
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_consent) {
      setState(
        () => _error = 'You must agree to the Privacy Notice to register.',
      );
      return;
    }

    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final AuthResult result = AuthService.instance.register(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (!result.isSuccess) {
      setState(() => _error = result.message);
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Account created',
          style: TextStyle(color: AppColors.text),
        ),
        content: const Text(
          'Your Eventra account is ready. In the full IT 107 system this step '
          'also sends a 6-digit verification code to your email.',
          style: TextStyle(color: AppColors.muted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _showPrivacyNotice() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Privacy Notice',
          style: TextStyle(color: AppColors.text),
        ),
        content: const SingleChildScrollView(
          child: Text(
            'Eventra collects your name, campus email, student ID, program, '
            'year level, optional organization, password and event reservations. '
            'These are used to create and protect your account, '
            'reserve slots, and send event updates.\n\n'
            'Passwords are stored as one-way hashes, never as plain text. Access is '
            'limited by role. Data is kept only for the current academic year unless '
            'the university requires a longer retention period.\n\n'
            'Under Republic Act No. 10173 (Data Privacy Act of 2012), you may ask '
            'the campus data protection officer to access, correct or erase your '
            'personal data. Contact: dpo@csucc.edu.ph.',
            style: TextStyle(
              color: AppColors.muted,
              height: 1.55,
              fontSize: 12.5,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create your account',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Join Eventra to discover and reserve campus events.',
              style: TextStyle(color: AppColors.muted, fontSize: 13.5),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            AppTextField(
              label: 'Full name',
              controller: _name,
              hint: 'Juan Dela Cruz',
              required: true,
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: _validateName,
            ),
            const SizedBox(height: 15),
            AppTextField(
              label: 'Campus email',
              controller: _email,
              hint: 'you@csucc.edu.ph',
              required: true,
              prefixIcon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: _validateEmail,
            ),
            const SizedBox(height: 15),
            AppTextField(
              label: 'Student ID',
              controller: _studentId,
              hint: 'xxxx-xxxx',
              required: true,
              prefixIcon: Icons.badge_outlined,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: _validateStudentId,
            ),
            const SizedBox(height: 15),
            _LabeledDropdown(
              label: 'Program',
              hint: 'Select your program',
              value: _program,
              items: const [
                'BS Information Technology',
                'BS Computer Engineering',
                'BS Electrical Engineering',
                'BS Education',
                'BS Nursing',
                'Other',
              ],
              onChanged: (value) => setState(() => _program = value),
              validator: (value) =>
                  value == null ? 'Please select your program.' : null,
            ),
            const SizedBox(height: 15),
            _LabeledDropdown(
              label: 'Year level',
              hint: 'Select your year level',
              value: _yearLevel,
              items: const [
                '1st year',
                '2nd year',
                '3rd year',
                '4th year',
                '5th year',
              ],
              onChanged: (value) => setState(() => _yearLevel = value),
              validator: (value) =>
                  value == null ? 'Please select your year level.' : null,
            ),
            const SizedBox(height: 15),
            AppTextField(
              label: 'Organization or club',
              controller: _organization,
              hint: 'Optional: e.g. CITE Society',
              required: false,
              optional: true,
              prefixIcon: Icons.groups_2_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) {
                final String v = (value ?? '').trim();
                if (v.isEmpty) {
                  return null;
                }
                if (v.length > 80) {
                  return 'Organization must be at most 80 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            AppTextField(
              label: 'Password',
              controller: _password,
              hint: 'At least 8 characters',
              required: true,
              obscure: true,
              prefixIcon: Icons.lock_outline_rounded,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              validator: _validatePassword,
            ),
            const SizedBox(height: 10),
            _StrengthBar(
              score: _strength,
              label: _strengthLabel,
              color: _strengthColor,
            ),
            const SizedBox(height: 15),
            AppTextField(
              label: 'Re-enter password',
              controller: _confirm,
              hint: 'Repeat your password',
              required: true,
              obscure: true,
              prefixIcon: Icons.lock_reset_rounded,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if ((value ?? '').isEmpty) return 'Re-enter your password.';
                if (value != _password.text) return 'Passwords do not match.';
                return null;
              },
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _consent,
                  onChanged: (value) =>
                      setState(() => _consent = value ?? false),
                  activeColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.dim),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'I have read the ',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        InkWell(
                          onTap: _showPrivacyNotice,
                          child: const Text(
                            'Privacy Notice',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const Text(
                          ' and agree to the processing of my personal data under RA 10173.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppButton(
              label: 'Create account',
              icon: Icons.person_add_alt_1_rounded,
              loading: _loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Already have an account? ',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Sign in',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ],
            ),
            const Text(
              'This is a UI demo. The full system sends an email OTP and stores '
              'only a bcrypt password hash on the server.',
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

class _StrengthBar extends StatelessWidget {
  const _StrengthBar({
    required this.score,
    required this.label,
    required this.color,
  });

  final int score;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List<Widget>.generate(4, (index) {
            final bool active = index < score;
            return Expanded(
              child: Container(
                height: 5,
                margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                decoration: BoxDecoration(
                  color: active ? color : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _LabeledDropdown extends StatelessWidget {
  const _LabeledDropdown({
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.validator,
  });

  final String label;
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Text(
              ' *',
              style: TextStyle(
                color: AppColors.danger,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: AppColors.card,
          hint: Text(
            hint,
            style: const TextStyle(color: AppColors.dim, fontSize: 13.5),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.dim,
          ),
          style: const TextStyle(color: AppColors.text, fontSize: 14),
          items: items
              .map(
                (String item) =>
                    DropdownMenuItem<String>(value: item, child: Text(item)),
              )
              .toList(),
          onChanged: onChanged,
          validator: validator,
        ),
      ],
    );
  }
}
