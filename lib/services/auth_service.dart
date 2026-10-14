import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  static final AuthService instance = AuthService._internal();
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Passcode required to register an Engineer account.
  /// Prevents unrestricted public engineer registration.
  static const String engineerSecretPasscode = 'ENG-SITE-2026';

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw 'Authentication failed: User account not found.';
      }

      // Fetch user profile from Firestore
      final appUser = await getUserProfile(user.uid);
      if (appUser == null) {
        await _auth.signOut();
        throw 'User profile does not exist in the database. Please contact the site administrator.';
      }

      if (!appUser.isActive) {
        await _auth.signOut();
        throw 'This account has been deactivated. Please contact the administrator.';
      }

      return appUser;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthError(e);
    } catch (e) {
      rethrow;
    }
  }

  /// Register an authorized account
  Future<AppUser> register({
    required String email,
    required String password,
    required String role,
    String? engineerPasscode,
  }) async {
    final cleanRole = role.toLowerCase().trim();

    // Verify role permissions
    if (cleanRole == AppRole.engineer) {
      if (engineerPasscode == null || engineerPasscode.trim() != engineerSecretPasscode) {
        throw 'Invalid Engineer Authorization Passcode. Unrestricted public engineer registration is not permitted.';
      }
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw 'Account creation failed.';
      }

      final appUser = AppUser(
        uid: user.uid,
        email: user.email ?? email.trim(),
        role: cleanRole,
        createdAt: DateTime.now(),
        isActive: true,
      );

      // Save user profile in Firestore
      await _firestore.collection('users').doc(user.uid).set(appUser.toMap());

      return appUser;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthError(e);
    } catch (e) {
      rethrow;
    }
  }

  /// Retrieve user profile from Firestore
  Future<AppUser?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return AppUser.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthError(e);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No registered account found with this email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please check your credentials.';
      case 'email-already-in-use':
        return 'An account with this email address already exists.';
      case 'invalid-email':
        return 'The email address format is invalid.';
      case 'weak-password':
        return 'The password is too weak. Please use at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes before trying again.';
      case 'network-request-failed':
        return 'Network connection error. Please check your internet connectivity.';
      default:
        return e.message ?? 'Authentication error occurred (${e.code}).';
    }
  }
}
