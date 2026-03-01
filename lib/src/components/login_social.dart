import 'package:flashcard_ds/external.dart';
import 'package:flutter/material.dart';

import 'package:me_login/l10n/app_localizations.dart';

import 'package:me_login/src/auth/auth_controller.dart';
import 'package:me_login/src/contracts/login_config.dart';

class LoginSocial extends StatelessWidget {
  final AuthController controller;
  final LoginConfig config;

  const LoginSocial({
    super.key,
    required this.controller,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    ButtonStyle socialButtonStyle() {
      return OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DSAppCornerRadius.xl),
        ),
        side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.5)),
        foregroundColor: theme.colorScheme.onSurface,
      );
    }

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => controller.signInWithGitHub(),
            style: socialButtonStyle(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'lib/assets/github_icon.png',
                  package: 'me_login',
                  height: 24,
                  color: isDark ? Colors.white : null,
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.github,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => controller.signInWithGoogle(),
            style: socialButtonStyle(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'lib/assets/google_icon.png',
                  package: 'me_login',
                  height: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.signInWithGoogle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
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
