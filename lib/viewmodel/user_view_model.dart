import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../repo/user_repo.dart';
import '../view/model/user_model.dart';

/// Turns Firebase errors into short readable messages.
String _readable(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'weak-password':
        return 'Password is too weak (use at least 6 characters).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase.';
      default:
        return e.message ?? 'Something went wrong. Try again.';
    }
  }
  return e.toString().replaceFirst('Exception: ', '');
}

class UserViewModel extends ChangeNotifier {
  final UserRepo _userRepo;

  UserViewModel({required UserRepo userRepo}) : _userRepo = userRepo;

  bool _loading = false;
  bool get loading => _loading;

  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _error = "";
  String? get error => _error;

  setErrror(String? value) {
    _error = value;
    notifyListeners();
  }

  String? _userID = "";
  String? get userID => _userID;

  setUserID(String? value) {
    _userID = value;
    notifyListeners();
  }

  UserModel? _user;
  UserModel? get user => _user;

  List<UserModel> _allusers = [];
  List<UserModel> get allusers => _allusers;

  // LOGIN
  Future<bool> login(String email, String password) async {
    setLoading(true);
    setErrror(null);

    try {
      final id = await _userRepo.login(email, password);
      setUserID(id);
      return true;
    } on Exception catch (e) {
      setErrror(_readable(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  // REGISTER
  Future<bool> register(String email, String password) async {
    setLoading(true);
    setErrror(null);

    try {
      final id = await _userRepo.register(email, password);
      setUserID(id);
      return true;
    } on Exception catch (e) {
      setErrror(_readable(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  // ADD USER
  Future<bool> addUser(String id, UserModel model) async {
    setLoading(true);
    setErrror(null);

    try {
      await _userRepo.addUser(id, model);
      return true;
    } on Exception catch (e) {
      setErrror(_readable(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  // FORGET PASSWORD
  Future<bool> forgetPassword(String email) async {
    setLoading(true);
    setErrror(null);

    try {
      await _userRepo.forgetPassword(email);
      return true;
    } on Exception catch (e) {
      setErrror(_readable(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  // LOGOUT
  Future<bool> logOut() async {
    setLoading(true);
    setErrror(null);

    try {
      await _userRepo.logOut();
      _user = null;
      setUserID(null);
      return true;
    } on Exception catch (e) {
      setErrror(_readable(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  // EDIT PROFILE
  Future<bool> editProfile(String id, UserModel model) async {
    setLoading(true);
    setErrror(null);

    try {
      await _userRepo.editProfile(id, model);
      _user = model;
      return true;
    } on Exception catch (e) {
      setErrror(_readable(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  // DELETE PROFILE
  Future<bool> deleteProfile(String id) async {
    setLoading(true);
    setErrror(null);

    try {
      await _userRepo.deleteProfile(id);
      return true;
    } on Exception catch (e) {
      setErrror(_readable(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  // GET USER BY ID
  Future<void> getUserById(String id) async {
    setLoading(true);
    setErrror(null);

    try {
      _user = await _userRepo.getUserById(id);
    } on Exception catch (e) {
      setErrror(_readable(e));
      _user = null;
    } finally {
      setLoading(false);
    }
  }

  // GET ALL USERS
  Future<void> getAllUser() async {
    setLoading(true);
    setErrror(null);

    try {
      _allusers = await _userRepo.getAllUSer();
    } on Exception catch (e) {
      setErrror(_readable(e));
      _allusers = [];
    } finally {
      setLoading(false);
    }
  }
}