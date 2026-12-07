import '../view/model/user_model.dart';

abstract class UserRepo {
  Future<String> login(String email, String password);
  Future<String> register(String email, String password);
  Future<void> addUser(String id, UserModel model);
  Future<void> editProfile(String id, UserModel model);
  Future<void> deleteProfile(String id);
  Future<void> forgetPassword(String email);
  Future<void> logOut();
  Future<UserModel> getUserById(String id);
  Future<List<UserModel>> getAllUSer();
}