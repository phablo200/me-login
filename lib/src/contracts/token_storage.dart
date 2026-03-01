import 'package:me_login/src/models/user_model.dart';

abstract class TokenStorage {
  Future<String?> getToken();
  Future<void> saveToken(UserModel user);
  Future<void> clearToken();
}
