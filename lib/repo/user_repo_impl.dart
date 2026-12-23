import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../view/model/user_model.dart';
import 'user_repo.dart';

class UserRepoImpl implements UserRepo {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // add user
  @override
  Future<void> addUser(String id, UserModel model) {
    return firestore.collection("users").doc(id).set(model.toMap());
  }

  // edit profile
  @override
  Future<void> editProfile(String id, UserModel model) {
    return firestore.collection("users").doc(id).set({
      'name': model.name,
      'photoUrl': model.photoUrl,
      'heightCm': model.heightCm,
      'weightKg': model.weightKg,
      'calorieGoal': model.calorieGoal,
      'weeklyGoal': model.weeklyGoal,
    }, SetOptions(merge: true));
  }

  // delete profile
  @override
  Future<void> deleteProfile(String id) {
    return firestore.collection("users").doc(id).delete();
  }

  // forget password
  @override
  Future<void> forgetPassword(String email) {
    return auth.sendPasswordResetEmail(email: email);
  }

  // logout
  @override
  Future<void> logOut() {
    return auth.signOut();
  }

  // get user by id
  @override
  Future<UserModel> getUserById(String id) async {
    final user = await firestore.collection("users").doc(id).get();
    final data = user.data();

    if (data == null) {
      final firebaseUser = auth.currentUser;
      final defaultUser = UserModel(
        id: id,
        name: firebaseUser?.displayName ?? firebaseUser?.email?.split('@').first ?? 'Athlete',
        email: firebaseUser?.email ?? '',
      );
      await firestore.collection("users").doc(id).set(defaultUser.toMap(), SetOptions(merge: true));
      return defaultUser;
    }

    return UserModel.fromMap({...data, 'id': id});
  }

  // get all users
  @override
  Future<List<UserModel>> getAllUSer() async {
    final query = await firestore.collection("users").get();

    final List<UserModel> users = [];
    for (int i = 0; i < query.docs.length; i++) {
      users.add(UserModel.fromMap(query.docs[i].data()));
    }
    return users;
  }

  // login
  @override
  Future<String> login(String email, String password) async {
    final user = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final userId = user.user?.uid;
    if (userId == null) {
      throw Exception("User not found");
    }
    return userId;
  }

  // register
  @override
  Future<String> register(String email, String password) async {
    final user = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final userId = user.user?.uid;
    if (userId == null) {
      throw Exception("User not found");
    }
    return userId;
  }
}