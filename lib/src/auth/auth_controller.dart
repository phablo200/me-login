import 'package:me_login/src/contracts/auth_api.dart';
import 'package:me_login/src/contracts/login_config.dart';
import 'package:me_login/src/contracts/token_storage.dart';
import 'package:me_login/src/contracts/user_cache_storage.dart';
import 'package:me_login/src/models/user_model.dart';

class AuthController {
  final AuthApi authApi;
  final TokenStorage tokenStorage;
  final UserCacheStorage userCacheStorage;
  final LoginConfig config;

  AuthController({
    required this.authApi,
    required this.tokenStorage,
    required this.userCacheStorage,
    required this.config,
  });

  Future<UserModel> signIn(String email, String password) async {
    final user = await authApi.login(email, password);
    userCacheStorage.setUser(user);
    await tokenStorage.saveToken(user);
    config.setAuthorizationBearer(user.token);
    return user;
  }

  Future<bool> checkAlreadyLogged() async {
    final token = await tokenStorage.getToken();
    if (token == null) return false;

    config.setAuthorizationBearer(token);

    final isConnected = config.isConnected?.call() ?? true;
    if (!isConnected) return true;

    try {
      final isAlive = await authApi.isTokenAlive();
      if (isAlive) return true;
    } catch (_) {
      // Any verification error should be treated as invalid session.
    }

    await signOut();
    return false;
  }

  UserModel? get authenticatedUser => userCacheStorage.getUser();

  Future<void> forgotPassword(String email) async {
    await authApi.forgotPassword(email);
  }

  Future<void> signOut() async {
    await tokenStorage.clearToken();
    userCacheStorage.clearSession();
    config.setAuthorizationBearer('');
    config.onLogout();
  }

  Future<UserModel> signInWithGitHub() async {
    final user = await authApi.githubSignIn();
    _handleLoginSuccess(user);
    return user;
  }

  Future<UserModel> signInWithGoogle() async {
    final user = await authApi.googleSignIn();
    _handleLoginSuccess(user);
    return user;
  }

  Future<void> _handleLoginSuccess(UserModel user) async {
    userCacheStorage.setUser(user);
    await tokenStorage.saveToken(user);
    config.setAuthorizationBearer(user.token);
  }
}
