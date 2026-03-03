import 'package:flutter/material.dart';

import 'package:me_login/l10n/app_localizations.dart';

class LoginDesktopInfo extends StatelessWidget {
  final String? logoPath;
  final String? loginMessage;

  const LoginDesktopInfo({super.key, this.logoPath, this.loginMessage});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(64.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (logoPath != null) ...[
              Hero(
                tag: 'login_logo',
                child: Image.asset(
                  logoPath!,
                  height: 240,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 48),
            ],
            Text(
              loginMessage ?? l10n.loginMessage,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.primary,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
