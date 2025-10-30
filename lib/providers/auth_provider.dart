import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? user;
  bool isLoading = false;
  String? error;

  /// Automatically set FirebaseAuth user on construct
  AuthProvider() {
    user = _authService.currentUser;
  }

  Future<void> signUp(String email, String password) async {
    _start();
    try {
      final u = await _authService.signUp(email, password);
      user = u;
      error = null;
    } catch (e) {
      error = e.toString();
    }
    _end();
  }

  Future<void> signIn(String email, String password) async {
    _start();
    try {
      final u = await _authService.signIn(email, password);
      user = u;
      error = null;
    } catch (e) {
      error = e.toString();
    }
    _end();
  }

  Future<void> signInWithGoogle() async {
    _start();
    try {
      final u = await _authService.signInWithGoogle();
      user = u;
      error = null;
    } catch (e) {
      error = e.toString();
    }
    _end();
  }

  Future<void> signOut() async {
    _start();
    try {
      await _authService.signOut();
      user = null;
      error = null;
    } catch (e) {
      error = e.toString();
    }
    _end();
  }

  Future<void> updateProfile({String? name, String? photoURL}) async {
    _start();
    try {
      await _authService.updateProfile(name: name, photoURL: photoURL);
      user = _authService.currentUser;
      error = null;
    } catch (e) {
      error = e.toString();
    }
    _end();
  }

  Future<void> resetPassword(String email) async {
    _start();
    try {
      await _authService.resetPassword(email);
      error = null;
    } catch (e) {
      error = e.toString();
    }
    _end();
  }

  void _start() {
    isLoading = true;
    error = null;
    notifyListeners();
  }

  void _end() {
    isLoading = false;
    notifyListeners();
  }
}
