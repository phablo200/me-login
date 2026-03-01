import 'package:me_login/src/models/user_model.dart';

abstract class AuthApi {
  Future<UserModel> login(String email, String password);
  Future<UserModel> signUp(String email, String name, String password);
  Future<void> forgotPassword(String email);
  Future<bool> isTokenAlive();
  Future<void> refreshToken();
  Future<UserModel> githubSignIn();
  Future<UserModel> googleSignIn();
}
