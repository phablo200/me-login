import 'package:flashcard_ds/external.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:me_login/l10n/app_localizations.dart';
import 'package:me_login/src/auth/auth_controller.dart';
import 'package:me_login/src/components/divider_login_widget.dart';
import 'package:me_login/src/components/login_desktop_info.dart';
import 'package:me_login/src/components/login_social.dart';
import 'package:me_login/src/components/signup_form.dart';
import 'package:me_login/src/contracts/login_config.dart';

class SignUpScreen extends StatefulWidget {
  final LoginConfig config;
  final AuthController controller;

  const SignUpScreen({
    super.key,
    required this.config,
    required this.controller,
  });

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool _isSaving = false;

  void _showMessage(String title, String content) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            child: Text(l10n.close),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _save({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      setState(() => _isSaving = true);
      final user =
          await widget.controller.authApi.signUp(email, name, password);
      widget.controller.userCacheStorage.setUser(user);
      await widget.controller.tokenStorage.saveToken(user);
      widget.config.setAuthorizationBearer(user.token);
      setState(() => _isSaving = false);
      if (mounted) {
        widget.config.onLoginSuccess(user: user, rememberMe: false, password: '');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage(
        AppLocalizations.of(context)!.oops,
        AppLocalizations.of(context)!.signupError,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = DSPlatformChecker.isMobile(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Row(
        children: [
          if (!isMobile) LoginDesktopInfo(logoPath: widget.config.logoPath),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border(
                  left: BorderSide(
                      color: colorScheme.onSurface.withOpacity(0.05)),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(DSAppSpacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isMobile && widget.config.logoPath != null) ...[
                      Center(
                        child: Image.asset(
                          widget.config.logoPath!,
                          height: 80,
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                    Text(
                      AppLocalizations.of(context)!.getStartedNow,
                      style: theme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 62.0),
                    SignupForm(isSaving: _isSaving, onSave: _save),
                    const SizedBox(height: DSAppSpacing.lg),
                    const DividerLoginWidget(),
                    const SizedBox(height: 62.0),
                    LoginSocial(
                      controller: widget.controller,
                      config: widget.config,
                    ),
                    const SizedBox(height: DSAppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(AppLocalizations.of(context)!.alreadyHaveAccount),
                        DSLink(
                          text: AppLocalizations.of(context)!.signIn,
                          onTap: () => context.pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
