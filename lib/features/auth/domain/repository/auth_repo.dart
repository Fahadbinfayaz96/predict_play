import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';


class AuthRepository {
  final FirebaseAuth _firebaseAuth;

  AuthRepository({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  // Login with email & password with proper error handling
  Future<UserModel?> logIn(String email, String password) async {
   
    try {
      final cred = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      final user = cred.user;
      if (user != null) {
        return UserModel(id: user.uid, email: user.email ?? '');
      }
      return null;
    } on FirebaseAuthException catch (e) {
            log("eee.........$e");
      switch (e.code) {
        case 'invalid-credential':
          throw Exception('Invalid email or password. Please check your credentials.');
        case 'user-not-found':
          throw Exception('No account found with this email.');
        case 'wrong-password':
          throw Exception('Incorrect password. Please try again.');
        case 'user-disabled':
          throw Exception('This account has been disabled. Please contact support.');
        case 'too-many-requests':
          throw Exception('Too many failed login attempts. Please try again later.');
        default:
          throw Exception('Login failed: ${e.message}');
      }
    } catch (e) {
      log("e.........$e");
      throw Exception('An unexpected error occurred. Please try again.');
    }
  }

  // Sign out
  Future<void> logOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  // Get current logged-in user (if any)
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        return UserModel(id: user.uid, email: user.email ?? '');
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get current user: $e');
    }
  }
}