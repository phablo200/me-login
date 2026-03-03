import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:me_login/l10n/app_localizations.dart';
import 'package:me_login/src/auth/auth_controller.dart';
import 'package:me_login/src/auth/default_auth_api.dart';
import 'package:me_login/src/contracts/login_config.dart';
import 'package:me_login/src/contracts/token_storage.dart';
import 'package:me_login/src/contracts/user_cache_storage.dart';
import 'package:me_login/src/models/user_model.dart';
import 'package:me_login/src/screens/forgot_password_screen.dart';
import 'package:me_login/src/screens/signin_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:me_login/src/screens/signup_screen.dart';

/// In-memory token storage for testing.
class _MockTokenStorage implements TokenStorage {
  String? _token;

  @override
  Future<String?> getToken() async => _token;

  @override
  Future<void> saveToken(UserModel user) async {
    _token = user.token;
  }

  @override
  Future<void> clearToken() async {
    _token = null;
  }
}

/// In-memory user cache for testing.
class _MockUserCacheStorage implements UserCacheStorage {
  UserModel? _user;

  @override
  UserModel? getUser() => _user;

  @override
  Future<UserModel?> getUserByEmail(String email) async =>
      _user?.email == email ? _user : null;

  @override
  void setUser(UserModel user) {
    _user = user;
  }

  @override
  void clearSession() {
    _user = null;
  }

  @override
  Future<void> init() async {}
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const MeLoginTestApp());
}

class MeLoginTestApp extends StatefulWidget {
  const MeLoginTestApp({super.key});

  @override
  State<MeLoginTestApp> createState() => _MeLoginTestAppState();
}

class _MeLoginTestAppState extends State<MeLoginTestApp> {
  late final LoginConfig _config;
  late final AuthController _controller;

  static String? _bearerToken;

  @override
  void initState() {
    super.initState();
    _config = LoginConfig(
      getBaseUrl: () => 'http://127.0.0.1:3005',
      setAuthorizationBearer: (token) => _bearerToken = token,
      getAuthorizationBearer: () => _bearerToken,
      onLoginSuccess: ({required UserModel user, required bool rememberMe, required String password}) {
        if (mounted) {
          final l10n = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.loginSuccessTest)),
          );
          context.go('/');
        }
      },
      onLogout: () => _bearerToken = null,
      checkConnection: () async {},
      isConnected: () => true,
      isDevMode: true,
      logoPath: 'packages/me_login/lib/assets/logo_me_brain.png',
    );

    final tokenStorage = _MockTokenStorage();
    final userCache = _MockUserCacheStorage();
    final authApi = DefaultAuthApi(_config);

    _controller = AuthController(
      authApi: authApi,
      tokenStorage: tokenStorage,
      userCacheStorage: userCache,
      config: _config,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFCC5800)),
        useMaterial3: true,
        textTheme: GoogleFonts.latoTextTheme(),
        scaffoldBackgroundColor: Colors.white,
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }

  GoRouter get _router {
    return GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => SignInScreen(
            config: _config,
            controller: _controller,
          ),
        ),
        GoRoute(
          path: '/signup',
          builder: (_, __) => SignUpScreen(
            config: _config,
            controller: _controller,
          ),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (_, __) => ForgotPasswordScreen(
            config: _config,
            controller: _controller,
          ),
        ),
      ],
    );
  }
}
