import '../models/user.dart';
import 'auth_result.dart';

/// Abstract interface for authentication services
/// 
/// Handles user authentication via Firebase (Google Sign-in, Phone OTP)
/// as specified in Requirements 1.1, 1.2, 1.3, 1.4, 1.5
abstract class IAuthService {
  /// Sign in with Google OAuth
  /// 
  /// Authenticates via Firebase and creates or retrieves the user profile.
  /// Returns [AuthResult] with success status and user data or error message.
  /// 
  /// Requirements: 1.1
  Future<AuthResult> signInWithGoogle();

  /// Send OTP to the provided phone number
  /// 
  /// Initiates phone number verification by sending an OTP.
  /// Throws [AuthException] if the phone number is invalid or sending fails.
  /// 
  /// Requirements: 1.2
  Future<void> sendOtp(String phoneNumber);

  /// Verify the OTP code for phone authentication
  /// 
  /// Completes phone number verification and creates or retrieves user profile.
  /// Returns [AuthResult] with success status and user data or error message.
  /// 
  /// Requirements: 1.2
  Future<AuthResult> verifyOtp(String phoneNumber, String otp);

  /// Sign out the current user
  /// 
  /// Clears the session token and all cached user-specific data.
  /// 
  /// Requirements: 1.5
  Future<void> signOut();

  /// Get the currently authenticated user
  /// 
  /// Returns null if no user is authenticated.
  User? get currentUser;

  /// Stream of authentication state changes
  /// 
  /// Emits the current user when auth state changes (sign in/out).
  /// Used for reactive UI updates.
  /// 
  /// Requirements: 1.3
  Stream<User?> get authStateChanges;

  /// Check if a user is currently authenticated
  bool get isAuthenticated;

  /// Get the current session token
  /// 
  /// Returns null if no user is authenticated.
  Future<String?> getIdToken();
}
