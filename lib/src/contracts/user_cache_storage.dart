import 'package:me_login/src/models/user_model.dart';

abstract class UserCacheStorage {
  UserModel? getUser();
  Future<UserModel?> getUserByEmail(String email);
  void setUser(UserModel user);
  void clearSession();
  Future<void> init();
}
