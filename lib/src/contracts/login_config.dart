import 'package:me_login/src/models/user_model.dart';

class LoginConfig {
  final String Function() getBaseUrl;
  final void Function(String token) setAuthorizationBearer;
  final String? Function()? getAuthorizationBearer;
  final void Function({
    required UserModel user,
    required bool rememberMe,
    required String password,
  }) onLoginSuccess;
  final void Function() onLogout;
  final Future<void> Function()? checkConnection;
  final bool Function()? isConnected;

  /// When true, sign-in form is pre-filled with [devEmail] and [devPassword].
  final bool isDevMode;

  /// Used when [isDevMode] is true. Defaults to phablovilasboas25@gmail.com.
  final String? devEmail;

  /// Used when [isDevMode] is true. Defaults to 123Mudar.
  final String? devPassword;

  /// The path to the logo asset to be displayed on the login screen.
  final String? logoPath;

  /// Optional custom message shown on desktop login info panel.
  /// When null, the default localized message from me_login is used.
  final String? loginMessage;

  /// Optional initial values that will pre-fill the login form when the config loads.
  final String? initialLogin;
  final String? initialPassword;
  final bool initialRememberMe;

  const LoginConfig({
    required this.getBaseUrl,
    required this.setAuthorizationBearer,
    this.getAuthorizationBearer,
    required this.onLoginSuccess,
    required this.onLogout,
    this.checkConnection,
    this.isConnected,
    this.isDevMode = false,
    this.devEmail,
    this.devPassword,
    this.logoPath,
    this.loginMessage,
    this.initialLogin,
    this.initialPassword,
    this.initialRememberMe = false,
  });
}
