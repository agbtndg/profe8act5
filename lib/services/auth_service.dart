import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:io' show Platform;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update user display name
      await userCredential.user?.updateDisplayName(name);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with email and password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    // Only sign out from Google on platforms that support it
    if (!Platform.isWindows) {
      await _googleSignIn.signOut();
    }
  }

  // Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      // Check platform - Google Sign In has limited support on Windows
      if (Platform.isWindows) {
        throw Exception(
          'Google Sign In is not fully supported on Windows desktop. '
          'Please use email/password login for testing, or test on mobile/web. '
          'For production, deploy to iOS, Android, or Web platforms.'
        );
      }

      print('Starting Google Sign In...');
      
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw Exception('Google sign in was cancelled by user');
      }

      print('Google user selected: ${googleUser.email}');

      // Obtain the auth details from the user
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      print('Google authentication obtained');

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('Firebase credential created');

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);

      print('Firebase sign in successful: ${userCredential.user?.email}');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Firebase auth error: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('Google sign in error: $e');
      
      // Parse common Android error codes
      String errorMessage = 'Google sign in failed';
      
      if (e.toString().contains('ApiException: 10:')) {
        errorMessage = 'Google Play Services Error (10): '
            'Please ensure:\n'
            '1. Google Play Services is installed and updated\n'
            '2. Your Firebase console has the correct SHA-1 fingerprint\n'
            '3. You\'re using a real Google account (not test account)\n'
            '4. Device has internet connection';
      } else if (e.toString().contains('ApiException: 12500')) {
        errorMessage = 'Google Play Services not available. Please install/update Google Play Services.';
      } else if (e.toString().contains('ApiException: 4:')) {
        errorMessage = 'Google Play Services configuration error. Check your google-services.json.';
      } else if (e.toString().contains('cancelled')) {
        errorMessage = 'Sign in cancelled by user';
      }
      
      throw errorMessage + '\n\nDetails: $e';
    }
  }

  // Check if user signed in with Google
  bool isGoogleUser() {
    final user = _auth.currentUser;
    if (user == null) return false;
    return user.providerData.any(
      (provider) => provider.providerId == 'google.com',
    );
  }

  // Password reset
  Future<void> resetPassword(String email) async {
    try {
      // Check if user exists and their provider
      try {
        final methods = await _auth.fetchSignInMethodsForEmail(email);
        if (methods.isEmpty) {
          throw Exception('No account found with this email address');
        }
        
        // If user signed up with Google, they need to use Google's account recovery
        if (methods.contains('google.com')) {
          throw Exception(
            'This account is linked to Google Sign In. '
            'Please use Google Account Recovery (https://accounts.google.com/signin/recovery) '
            'to reset your password.'
          );
        }
      } catch (e) {
        if (e.toString().contains('google.com')) {
          rethrow;
        }
      }

      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Handle Firebase auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists with that email.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }
}
