import 'package:dailymeal/data/models/AuthUser.dart';

abstract class AuthRepository {
  Future<AuthUser> login(String email, String password);
  Future<void> logout();
  Future<AuthUser?> currentUser();
  Stream<AuthUser?> authStateChanges();
}