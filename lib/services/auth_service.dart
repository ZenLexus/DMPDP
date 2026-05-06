import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import 'firestore_service.dart';

// ── Auth Service ─────────────────────────────────────────────
class AuthService {
  static final _auth = FirebaseAuth.instance;

  static Stream<User?> get authStateChanges => _auth.authStateChanges();
  static User? get currentUser => _auth.currentUser;

  static Future<UserCredential> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  static Future<UserCredential> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  static Future<void> signOut() => _auth.signOut();

  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}

// ── App State Provider ────────────────────────────────────────
class AppState extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  String get role => _currentUser?.role ?? '';

  void _setLoading(bool v) { _isLoading = v; notifyListeners(); }
  void clearError() { _errorMessage = null; notifyListeners(); }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final cred = await AuthService.signIn(email, password);
      final user = await FirestoreService.getUser(cred.user!.uid);
      if (user == null) {
        _errorMessage = 'User profile not found.';
        _setLoading(false);
        return false;
      }
      _currentUser = user;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    required String purok,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final cred = await AuthService.signUp(email, password);
      final user = UserModel(
        uid: cred.user!.uid,
        name: name,
        email: email,
        role: role,
        purok: purok,
        createdAt: DateTime.now(),
        avatarInitials: name.isNotEmpty ? name[0].toUpperCase() : '?',
      );
      await FirestoreService.createUser(user);
      _currentUser = user;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _setLoading(false);
      return false;
    }
  }

  Future<void> signOut() async {
    await AuthService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> loadUser(String uid) async {
    _currentUser = await FirestoreService.getUser(uid);
    notifyListeners();
  }

  void updateLocalUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':   return 'No account found with that email.';
      case 'wrong-password':   return 'Incorrect password.';
      case 'email-already-in-use': return 'Email is already in use.';
      case 'weak-password':    return 'Password must be at least 6 characters.';
      case 'invalid-email':    return 'Invalid email address.';
      default: return 'Authentication error. Please try again.';
    }
  }
}
