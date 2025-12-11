import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'dart:html' as html if (dart.library.html) 'dart:html';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Lazy initialization for GoogleSignIn to handle web clientId requirement
  GoogleSignIn? _googleSignIn;
  bool? _googleSignInAvailable; // null = not checked yet, true = available, false = not available
  String? _googleSignInError;
  
  // Check if Google Sign-In is available without initializing it
  bool get isGoogleSignInAvailable {
    if (_googleSignInAvailable == null) {
      _checkGoogleSignInAvailability();
    }
    // On web, assume available (like it worked before) - errors will be caught when actually used
    if (kIsWeb && _googleSignInAvailable == false) {
      return true; // Allow trying on web, like it worked before
    }
    return _googleSignInAvailable ?? false;
  }
  
  String? get googleSignInError => _googleSignInError;
  
  void _checkGoogleSignInAvailability() {
    if (_googleSignInAvailable != null) return;
    
    // #region agent log
    if (kDebugMode) print('[ROOT_CAUSE] _checkGoogleSignInAvailability:entry kIsWeb=$kIsWeb');
    // #endregion
    
    // On web, don't create GoogleSignIn during availability check
    // It requires clientId which we'll provide when actually needed
    // This prevents the async assertion error during initialization
    if (kIsWeb) {
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] _checkGoogleSignInAvailability:web_skip_creation');
      // #endregion
      // On web, mark as available (we'll create it with clientId when needed)
      _googleSignInAvailable = true;
      _googleSignIn = null; // Will be created with clientId when actually used
      return;
    }
    
    // For non-web platforms, try to create GoogleSignIn - works without special config
    try {
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] _checkGoogleSignInAvailability:before_GoogleSignIn_creation');
      // #endregion
      final testSignIn = GoogleSignIn();
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] _checkGoogleSignInAvailability:created_successfully');
      // #endregion
      _googleSignInAvailable = true;
      _googleSignIn = testSignIn;
    } catch (e) {
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] _checkGoogleSignInAvailability:catch_block error=$e errorType=${e.runtimeType} kIsWeb=$kIsWeb');
      // #endregion
      // Catch any error during GoogleSignIn initialization
      // This prevents the app from crashing when Google Sign-In is not configured
      _googleSignInAvailable = false;
      _googleSignInError = e.toString();
      _googleSignIn = null;
      // Log the error for debugging but don't throw
      if (kDebugMode) {
        print('Google Sign-In initialization failed: $e');
      }
    }
  }
  
  GoogleSignIn? get googleSignIn {
    if (!isGoogleSignInAvailable) {
      return null;
    }
    return _googleSignIn;
  }

  // Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    // Validate Firebase is initialized
    if (!_isFirebaseInitialized()) {
      throw 'Firebase is not properly configured. Please check your Firebase setup.';
    }
    
    // Validate inputs
    if (email.trim().isEmpty) {
      throw 'Email cannot be empty.';
    }
    if (password.isEmpty) {
      throw 'Password cannot be empty.';
    }
    if (password.length < 6) {
      throw 'Password must be at least 6 characters.';
    }
    
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase errors
      if (e.code == 'invalid-api-key' || e.code == 'api-key-not-valid') {
        throw 'Firebase API key is invalid. Please run: flutterfire configure';
      }
      throw _handleAuthException(e);
    } catch (e) {
      final errorMsg = e.toString();
      if (errorMsg.contains('YOUR_') || errorMsg.contains('apiKey')) {
        throw 'Firebase is not properly configured. Please run: flutterfire configure';
      }
      throw 'An unexpected error occurred: ${e.toString()}';
    }
  }
  
  // Check if Firebase is properly initialized
  bool _isFirebaseInitialized() {
    try {
      // Try to access Firebase Auth instance
      FirebaseAuth.instance;
      return true;
    } catch (e) {
      return false;
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred: ${e.toString()}';
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    // #region agent log
    if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:entry kIsWeb=$kIsWeb isAvailable=${isGoogleSignInAvailable} _available=$_googleSignInAvailable _signIn_null=${_googleSignIn == null}');
    // #endregion
    
    // On web, allow trying even if availability check failed - it worked before
    if (!kIsWeb && !isGoogleSignInAvailable) {
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:blocked_non_web');
      // #endregion
      throw 'Google Sign-In is not available. ${_googleSignInError ?? "Unknown error"}';
    }
    
    try {
      // Get or create GoogleSignIn instance - on web, always create with clientId
      GoogleSignIn signIn;
      
      // On web, always create a new instance with clientId (even if one exists)
      // because the existing one might have been created without clientId
      if (kIsWeb) {
        // #region agent log
        if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:creating_new_with_clientId kIsWeb=$kIsWeb');
        // #endregion
        // On web, get clientId from meta tag
        final clientId = _getWebClientId();
        // #region agent log
        if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:web_clientId clientId=$clientId');
        // #endregion
        
        // If clientId is null, the meta tag is not set - show helpful error
        if (clientId == null) {
          // #region agent log
          if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:clientId_null_throwing_error');
          // #endregion
          throw 'Google Sign-In is not configured for web. Please add the client ID meta tag to web/index.html. See FIREBASE_SETUP.md for instructions.';
        }
        
        signIn = GoogleSignIn(clientId: clientId);
        // Store the new instance
        _googleSignIn = signIn;
        _googleSignInAvailable = true;
        _googleSignInError = null;
      } else if (_googleSignIn != null) {
        // #region agent log
        if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:using_existing');
        // #endregion
        // On non-web platforms, use existing instance
        signIn = _googleSignIn!;
      } else {
        // #region agent log
        if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:creating_new');
        // #endregion
        // Create new instance for non-web
        signIn = GoogleSignIn();
        _googleSignIn = signIn;
        _googleSignInAvailable = true;
        _googleSignInError = null;
      }
      
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:created_successfully');
      // #endregion
      
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:before_signIn_call');
      // #endregion
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await signIn.signIn();
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:after_signIn_call googleUser_null=${googleUser == null}');
      // #endregion

      if (googleUser == null) {
        // #region agent log
        if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:user_canceled');
        // #endregion
        // User canceled the sign-in
        return null;
      }

      // Obtain the auth details from the request
      GoogleSignInAuthentication googleAuth;
      try {
        // #region agent log
        if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:before_authentication_call');
        // #endregion
        googleAuth = await googleUser.authentication;
        // #region agent log
        if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:after_authentication_call');
        // #endregion
      } catch (e) {
        final errorMsg = e.toString();
        // #region agent log
        if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:authentication_error errorMsg=$errorMsg');
        // #endregion
        
        // Check if it's a People API error
        if (errorMsg.contains('People API') || errorMsg.contains('people.googleapis.com') || errorMsg.contains('SERVICE_DISABLED')) {
          // #region agent log
          if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:People_API_error');
          // #endregion
          throw 'People API is not enabled in your Google Cloud project. Please enable it:\n1. Go to: https://console.developers.google.com/apis/api/people.googleapis.com/overview?project=651751295679\n2. Click "Enable"\n3. Wait a few minutes for it to propagate\n4. Try signing in again';
        }
        // Re-throw other errors
        rethrow;
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential =
          await _auth.signInWithCredential(credential);
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:success userId=${userCredential.user?.uid}');
      // #endregion
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:FirebaseAuthException code=${e.code} message=${e.message}');
      // #endregion
      throw _handleAuthException(e);
    } catch (e) {
      final errorMsg = e.toString();
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:catch_block errorMsg=$errorMsg errorType=${e.runtimeType} kIsWeb=$kIsWeb contains_ClientID=${errorMsg.contains('ClientID not set')} contains_client_id=${errorMsg.contains('client_id')} contains_clientId=${errorMsg.contains('clientId')}');
      // #endregion
      // Handle Google Sign-In web client ID error
      if (kIsWeb && errorMsg.contains('ClientID not set')) {
        // #region agent log
        if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:throwing_web_error');
        // #endregion
        throw 'Google Sign-In is not configured for web. Please add the client ID meta tag to web/index.html. See FIREBASE_SETUP.md for instructions.';
      }
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] signInWithGoogle:throwing_generic_error errorMsg=$errorMsg');
      // #endregion
      throw 'An unexpected error occurred: ${e.toString()}';
    }
  }
  
  // Get web client ID from meta tag
  String? _getWebClientId() {
    if (!kIsWeb) return null;
    
    try {
      // Try to read from meta tag - this is the only reliable way
      final metaTag = html.document.querySelector('meta[name="google-signin-client_id"]');
      if (metaTag != null) {
        final clientId = metaTag.getAttribute('content');
        if (clientId != null && clientId.isNotEmpty && !clientId.contains('YOUR_')) {
          // #region agent log
          if (kDebugMode) print('[ROOT_CAUSE] _getWebClientId:found_in_meta clientId=$clientId');
          // #endregion
          return clientId;
        }
      }
      
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] _getWebClientId:not_found_in_meta');
      // #endregion
    } catch (e) {
      // #region agent log
      if (kDebugMode) print('[ROOT_CAUSE] _getWebClientId:error error=$e');
      // #endregion
    }
    
    // Return null if not found - will cause error which we'll handle gracefully
    return null;
  }

  // Sign out
  Future<void> signOut() async {
    try {
      // Check if the user signed in with Google before signing out
      final currentUser = _auth.currentUser;
      final signedInWithGoogle = currentUser != null &&
          currentUser.providerData.any((provider) => provider.providerId == 'google.com');
      
      // Always sign out from Firebase first
      await _auth.signOut();
      
      // Only try to sign out from Google Sign-In if:
      // 1. The user actually signed in with Google (not email/password)
      // 2. GoogleSignIn is available
      if (signedInWithGoogle) {
        final signIn = googleSignIn;
        
        if (signIn != null) {
          try {
            // Try to sign out from Google Sign-In
            // This may fail if GoogleSignIn is not properly configured (e.g., missing client ID on web)
            await signIn.signOut();
          } catch (googleSignOutError) {
            // If Google Sign-In sign out fails (e.g., due to missing client ID),
            // we silently continue since Firebase sign out already succeeded
            // This prevents the error from blocking the sign out process
            if (kDebugMode) {
              print('Google Sign-In sign out failed (may not be configured): $googleSignOutError');
            }
          }
        }
      }
    } catch (e) {
      // Only throw if Firebase sign out failed
      throw 'Error signing out: ${e.toString()}';
    }
  }

  // Reset password
  Future<void> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred: ${e.toString()}';
    }
  }

  // Handle Firebase Auth exceptions and return user-friendly messages
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak. Please use a stronger password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'requires-recent-login':
        return 'This operation requires recent authentication. Please log in again.';
      case 'invalid-api-key':
      case 'api-key-not-valid':
        return 'Firebase API key is invalid. Please configure Firebase properly.';
      case 'app-not-authorized':
        return 'Firebase app is not authorized. Please check your Firebase configuration.';
      default:
        // Check if error message contains configuration issues
        final message = e.message ?? 'An authentication error occurred.';
        if (message.contains('YOUR_') || message.contains('apiKey')) {
          return 'Firebase is not properly configured. Please run: flutterfire configure';
        }
        return message;
    }
  }
}

