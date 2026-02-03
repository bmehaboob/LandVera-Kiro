import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';

import '../models/user.dart';
import 'auth_exception.dart';
import 'auth_result.dart';
import 'i_auth_service.dart';

/// Firebase implementation of [IAuthService]
/// 
/// Handles authentication via Google Sign-in and Phone OTP
/// as specified in Requirements 1.1, 1.2, 1.5
class FirebaseAuthService implements IAuthService {
  final firebase.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final Box<User> _userBox;

  /// Verification ID for phone OTP flow
  String? _verificationId;

  /// Resend token for phone OTP flow
  int? _resendToken;

  /// Controller for auth state changes
  final _authStateController = StreamController<User?>.broadcast();

  /// Cached current user
  User? _currentUser;

  FirebaseAuthService({
    firebase.FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    required Box<User> userBox,
  })  : _firebaseAuth = firebaseAuth ?? firebase.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _userBox = userBox {
    // Listen to Firebase auth state changes
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(firebase.User? firebaseUser) {
    if (firebaseUser == null) {
      _currentUser = null;
      _authStateController.add(null);
    } else {
      // Try to get cached user or create from Firebase user
      _currentUser = _userBox.get(firebaseUser.uid) ??
          _createUserFromFirebase(firebaseUser);
      _authStateController.add(_currentUser);
    }
  }

  User _createUserFromFirebase(firebase.User firebaseUser) {
    final now = DateTime.now();
    return User(
      userId: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName ?? 'User',
      phone: firebaseUser.phoneNumber,
      photoUrl: firebaseUser.photoURL,
      preferences: const UserPreferences(),
      subscriptionStatus: SubscriptionStatus.free,
      role: UserRole.user,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  User? get currentUser => _currentUser;

  @override
  bool get isAuthenticated => _currentUser != null;

  @override
  Stream<User?> get authStateChanges => _authStateController.stream;

  @override
  Future<String?> getIdToken() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) return null;
    return firebaseUser.getIdToken();
  }

  /// Sign in with Google OAuth
  /// 
  /// Requirements: 1.1
  @override
  Future<AuthResult> signInWithGoogle() async {
    try {
      // Trigger the Google Sign-In flow
      final googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        // User cancelled the sign-in
        return AuthResult.fromException(
          const AuthException(
            type: AuthExceptionType.cancelled,
            message: 'Google sign-in was cancelled.',
          ),
        );
      }

      // Obtain the auth details from the request
      final googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = firebase.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        return AuthResult.failure('Failed to authenticate with Google.');
      }

      // Create or retrieve user profile
      final user = await _getOrCreateUser(firebaseUser);
      _currentUser = user;
      
      return AuthResult.success(user);
    } on firebase.FirebaseAuthException catch (e) {
      final exception = AuthException.fromFirebaseCode(e.code, e);
      return AuthResult.fromException(exception);
    } catch (e) {
      return AuthResult.failure('An unexpected error occurred: $e');
    }
  }

  /// Send OTP to phone number
  /// 
  /// Requirements: 1.2
  @override
  Future<void> sendOtp(String phoneNumber) async {
    final completer = Completer<void>();

    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (firebase.PhoneAuthCredential credential) async {
        // Auto-verification on Android (not used in this flow)
      },
      verificationFailed: (firebase.FirebaseAuthException e) {
        final exception = AuthException.fromFirebaseCode(e.code, e);
        completer.completeError(exception);
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        completer.complete();
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
      forceResendingToken: _resendToken,
    );

    return completer.future;
  }

  /// Verify OTP and complete phone authentication
  /// 
  /// Requirements: 1.2
  @override
  Future<AuthResult> verifyOtp(String phoneNumber, String otp) async {
    try {
      if (_verificationId == null) {
        return AuthResult.fromException(
          const AuthException(
            type: AuthExceptionType.otpExpired,
            message: 'Verification session expired. Please request a new OTP.',
          ),
        );
      }

      // Create credential with the OTP
      final credential = firebase.PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      // Sign in with the credential
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        return AuthResult.failure('Failed to verify phone number.');
      }

      // Clear verification state
      _verificationId = null;
      _resendToken = null;

      // Create or retrieve user profile
      final user = await _getOrCreateUser(firebaseUser);
      _currentUser = user;

      return AuthResult.success(user);
    } on firebase.FirebaseAuthException catch (e) {
      final exception = AuthException.fromFirebaseCode(e.code, e);
      return AuthResult.fromException(exception);
    } catch (e) {
      return AuthResult.failure('An unexpected error occurred: $e');
    }
  }

  /// Sign out and clear session
  /// 
  /// Requirements: 1.5
  @override
  Future<void> signOut() async {
    // Sign out from Google
    await _googleSignIn.signOut();
    
    // Sign out from Firebase
    await _firebaseAuth.signOut();
    
    // Clear cached user data
    if (_currentUser != null) {
      await _userBox.delete(_currentUser!.userId);
    }
    
    // Clear verification state
    _verificationId = null;
    _resendToken = null;
    
    // Update state
    _currentUser = null;
    _authStateController.add(null);
  }

  /// Get existing user or create new one from Firebase user
  Future<User> _getOrCreateUser(firebase.User firebaseUser) async {
    // Check if user exists in local cache
    var user = _userBox.get(firebaseUser.uid);
    
    if (user != null) {
      // Update user with latest Firebase data
      user = user.copyWith(
        email: firebaseUser.email ?? user.email,
        displayName: firebaseUser.displayName ?? user.displayName,
        phone: firebaseUser.phoneNumber ?? user.phone,
        photoUrl: firebaseUser.photoURL ?? user.photoUrl,
        updatedAt: DateTime.now(),
      );
    } else {
      // Create new user
      user = _createUserFromFirebase(firebaseUser);
    }
    
    // Save to local cache
    await _userBox.put(user.userId, user);
    
    return user;
  }

  /// Dispose resources
  void dispose() {
    _authStateController.close();
  }
}
