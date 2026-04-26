import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  /// Stream to monitor auth state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Returns the currently logged in user.
  User? get currentUser => _auth.currentUser;

  /// Sign up logic with ROLLBACK mechanism.
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
    required String cafeteria,
    bool isAdmin = false,
  }) async {
    UserCredential? credential;
    try {
      // 1. Create Auth User
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Attempt Firestore Write
      if (credential.user != null) {
        await _firestoreService.createUserProfile(credential.user!.uid, {
          'name': name,
          'email': email,
          'isAdmin': isAdmin,
          'cafeteria': cafeteria,
          'createdAt': DateTime.now().toIso8601String(),
        });
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // 3. ROLLBACK
      if (credential?.user != null) {
        await credential!.user!.delete();
      }
      throw Exception('Sign up failed during profile creation: $e');
    }
  }

  /// Simple login.
  Future<UserCredential> login(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('An unexpected error occurred during login.');
    }
  }

  /// Secure logout.
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Failed to log out safely.');
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password': return 'The password provided is too weak.';
      case 'email-already-in-use': return 'The account already exists for that email.';
      case 'invalid-email': return 'The email address is not valid.';
      case 'user-not-found': return 'No user found for that email.';
      case 'wrong-password': return 'Incorrect password provided.';
      case 'network-request-failed': return 'Network error. Please check your connection.';
      default: return e.message ?? 'Authentication error occurred.';
    }
  }
}
