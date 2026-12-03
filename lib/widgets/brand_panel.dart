import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The left-hand brand panel used by both the login and registration pages.
/// On narrow screens the caller shows a compact version above the form.
class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final List<(IconData, String, String)> features = [
      (
        Icons.auto_awesome_rounded,
        'Discover campus events',
        'Find org fairs, seminars, sports and workshops in one feed.',
      ),
      (
        Icons.confirmation_number_outlined,
        'Reserve your slot',
        'Register in seconds and keep every ticket in one place.',
      ),
      (
        Icons.shield_outlined,
        'Protected accounts',
        'Passwords, consent and sessions are treated as sensitive data.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 44 : 52,
              height: compact ? 44 : 52,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.45),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.event_available_rounded,
                color: Colors.white,
                size: compact ? 24 : 28,
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EVENTRA',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: compact ? 20 : 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                ),
                const Text(
                  'CAMPUS EVENT PORTAL',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.2,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: compact ? 22 : 44),
        if (!compact)
          const Text(
            'Your campus,\none feed.',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 48,
              height: 1.05,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.6,
            ),
          ),
        if (!compact) const SizedBox(height: 16),
        Text(
          compact
              ? 'Sign in to discover and reserve campus events.'
              : 'Discover org fairs, seminars, sports and workshops. '
                    'Reserve a slot and keep every ticket in one place.',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: compact ? 13 : 15,
            height: 1.6,
          ),
        ),
        SizedBox(height: compact ? 18 : 38),
        ...features.map(
          (feature) => Padding(
            padding: EdgeInsets.only(bottom: compact ? 12 : 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(feature.$1, color: AppColors.primary, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feature.$2,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        feature.$3,
                        style: const TextStyle(
                          color: AppColors.dim,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
