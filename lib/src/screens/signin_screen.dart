import 'package:flashcard_ds/external.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:me_login/l10n/app_localizations.dart';
import 'package:me_login/src/auth/auth_controller.dart';
import 'package:me_login/src/components/divider_login_widget.dart';
import 'package:me_login/src/components/login_desktop_info.dart';
import 'package:me_login/src/components/login_social.dart';
import 'package:me_login/src/components/signin_form.dart';
import 'package:me_login/src/contracts/login_config.dart';

class SignInScreen extends StatefulWidget {
  final LoginConfig config;
  final AuthController controller;

  const SignInScreen({
    super.key,
    required this.config,
    required this.controller,
  });

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isSending = false;
  String? _initialEmail;
  String? _initialPassword;
  bool _initialRememberMe = false;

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

  Future<void> _login({
    required String login,
    required String password,
    required bool rememberMe,
  }) async {
    await widget.config.checkConnection?.call();
    final isConnected = widget.config.isConnected?.call() ?? true;
    if (!isConnected) {
      final user =
          await widget.controller.userCacheStorage.getUserByEmail(login);
      if (user != null) {
        widget.config.setAuthorizationBearer(user.oneWeekToken);
        widget.controller.userCacheStorage.setUser(user);
        if (mounted)
          widget.config.onLoginSuccess(
              user: user, rememberMe: rememberMe, password: password);
        return;
      }
      if (!mounted) return;
      _showMessage(
        AppLocalizations.of(context)!.attention,
        AppLocalizations.of(context)!.loginOfflineError,
      );
      return;
    }

    try {
      setState(() => _isSending = true);
      final user = await widget.controller.signIn(login, password);
      if (!mounted) return;
      setState(() => _isSending = false);
      widget.config.onLoginSuccess(
          user: user, rememberMe: rememberMe, password: password);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSending = false);
      _showMessage(
        AppLocalizations.of(context)!.oops,
        AppLocalizations.of(context)!.loginError,
      );
    }
  }

  Future<void> _checkAlreadyLogged() async {
    final isAlreadyLogged = await widget.controller.checkAlreadyLogged();
    if (isAlreadyLogged) {
      await widget.config.checkConnection?.call();
      final user = widget.controller.authenticatedUser;
      if (mounted && user != null) {
        widget.config
            .onLoginSuccess(user: user, rememberMe: false, password: '');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _initialEmail = widget.config.initialLogin;
    _initialPassword = widget.config.initialPassword;
    _initialRememberMe = widget.config.initialRememberMe;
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
          if (!isMobile)
            Expanded(
              flex: 1,
              child: Container(
                color: Theme.of(context).brightness == Brightness.dark
                    ? colorScheme.surfaceContainerHighest.withOpacity(0.1)
                    : const Color(0xFFFFF8F5),
                child: LoginDesktopInfo(
                  logoPath: widget.config.logoPath,
                  loginMessage: widget.config.loginMessage,
                ),
              ),
            ),
          Expanded(
            flex: 1,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: isMobile
                    ? null
                    : Border(
                        left: BorderSide(
                          color: colorScheme.onSurface.withOpacity(0.1),
                        ),
                      ),
              ),
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(DSAppSpacing.lg),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isMobile && widget.config.logoPath != null) ...[
                          Center(
                            child: Hero(
                              tag: 'login_logo',
                              child: Image.asset(
                                widget.config.logoPath!,
                                height: 100,
                              ),
                            ),
                          ),
                          const SizedBox(height: 48),
                        ],
                        Text(
                          AppLocalizations.of(context)!.welcomeBack,
                          style: theme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: colorScheme.primary,
                            letterSpacing: -1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(context)!.enterCredentials,
                          style: theme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 62.0),
                        SigninForm(
                          onForgetPassword: () =>
                              context.push('/forgot-password'),
                          onLogin: _login,
                          isSending: _isSending,
                          initialEmail: _initialEmail ??
                              (widget.config.isDevMode
                                  ? (widget.config.devEmail ??
                                      'phablovilasboas25@gmail.com')
                                  : null),
                          initialPassword: _initialPassword ??
                              (widget.config.isDevMode
                                  ? (widget.config.devPassword ?? '123Mudar!')
                                  : null),
                          initialRememberMe: _initialRememberMe,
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
                            Text(AppLocalizations.of(context)!.dontHaveAccount),
                            DSLink(
                              text: AppLocalizations.of(context)!.signUp,
                              onTap: () => context.push('/signup'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
