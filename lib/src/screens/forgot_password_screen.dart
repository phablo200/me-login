import 'package:flashcard_ds/external.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:me_login/l10n/app_localizations.dart';
import 'package:me_login/src/auth/auth_controller.dart';
import 'package:me_login/src/components/divider_login_widget.dart';
import 'package:me_login/src/components/forgot_password_form.dart';
import 'package:me_login/src/components/login_desktop_info.dart';
import 'package:me_login/src/components/login_social.dart';
import 'package:me_login/src/contracts/login_config.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final LoginConfig config;
  final AuthController controller;

  const ForgotPasswordScreen({
    super.key,
    required this.config,
    required this.controller,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  bool _isSending = false;

  Future<void> _checkAlreadyLogged() async {
    final isAlreadyLogged = await widget.controller.checkAlreadyLogged();
    if (isAlreadyLogged) {
      await widget.config.checkConnection?.call();
      final user = widget.controller.authenticatedUser;
      if (mounted && user != null) widget.config.onLoginSuccess(user: user, rememberMe: false, password: '');
    }
  }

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

  Future<void> _sendPassword(String email) async {
    if (email.trim().isEmpty) {
      _showMessage(
        AppLocalizations.of(context)!.attention,
        AppLocalizations.of(context)!.emailRequired,
      );
      return;
    }
    try {
      setState(() => _isSending = true);
      await widget.controller.forgotPassword(email);
      if (!mounted) return;
      setState(() => _isSending = false);
      _showMessage(
        AppLocalizations.of(context)!.success,
        AppLocalizations.of(context)!.forgotPasswordSuccess,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      _showMessage(
        AppLocalizations.of(context)!.oops,
        AppLocalizations.of(context)!.sendEmailError,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _checkAlreadyLogged();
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
                      AppLocalizations.of(context)!.youForgotPassword,
                      style: theme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context)!.enterEmailToReset,
                      style: theme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 62.0),
                    ForgotPasswordForm(
                      onSendEmail: _sendPassword,
                      isSending: _isSending,
                    ),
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
                          onTap: () => context.push('/'),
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
