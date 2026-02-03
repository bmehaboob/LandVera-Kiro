/// Authentication exception types
enum AuthExceptionType {
  /// Invalid credentials provided
  invalidCredentials,
  /// User account not found
  userNotFound,
  /// User account disabled
  userDisabled,
  /// Email already in use
  emailAlreadyInUse,
  /// Invalid phone number format
  invalidPhoneNumber,
  /// Invalid OTP code
  invalidOtp,
  /// OTP expired
  otpExpired,
  /// Too many requests
  tooManyRequests,
  /// Network error
  networkError,
  /// Operation cancelled by user
  cancelled,
  /// Unknown error
  unknown,
}

/// Exception thrown during authentication operations
class AuthException implements Exception {
  /// The type of authentication error
  final AuthExceptionType type;

  /// Human-readable error message
  final String message;

  /// Original error code from the auth provider
  final String? code;

  /// Original exception that caused this error
  final dynamic originalError;

  const AuthException({
    required this.type,
    required this.message,
    this.code,
    this.originalError,
  });

  /// Creates an AuthException from a Firebase Auth error code
  factory AuthException.fromFirebaseCode(String code, [dynamic originalError]) {
    final type = _mapFirebaseCode(code);
    return AuthException(
      type: type,
      message: _getMessageForType(type),
      code: code,
      originalError: originalError,
    );
  }

  static AuthExceptionType _mapFirebaseCode(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'invalid-verification-code':
        return AuthExceptionType.invalidCredentials;
      case 'user-not-found':
        return AuthExceptionType.userNotFound;
      case 'user-disabled':
        return AuthExceptionType.userDisabled;
      case 'email-already-in-use':
        return AuthExceptionType.emailAlreadyInUse;
      case 'invalid-phone-number':
        return AuthExceptionType.invalidPhoneNumber;
      case 'invalid-verification-id':
      case 'session-expired':
        return AuthExceptionType.otpExpired;
      case 'too-many-requests':
        return AuthExceptionType.tooManyRequests;
      case 'network-request-failed':
        return AuthExceptionType.networkError;
      case 'cancelled':
      case 'popup-closed-by-user':
        return AuthExceptionType.cancelled;
      default:
        return AuthExceptionType.unknown;
    }
  }

  static String _getMessageForType(AuthExceptionType type) {
    switch (type) {
      case AuthExceptionType.invalidCredentials:
        return 'Invalid credentials provided. Please check and try again.';
      case AuthExceptionType.userNotFound:
        return 'No account found with these credentials.';
      case AuthExceptionType.userDisabled:
        return 'This account has been disabled. Please contact support.';
      case AuthExceptionType.emailAlreadyInUse:
        return 'An account already exists with this email.';
      case AuthExceptionType.invalidPhoneNumber:
        return 'Invalid phone number format. Please enter a valid number.';
      case AuthExceptionType.invalidOtp:
        return 'Invalid verification code. Please check and try again.';
      case AuthExceptionType.otpExpired:
        return 'Verification code has expired. Please request a new one.';
      case AuthExceptionType.tooManyRequests:
        return 'Too many attempts. Please try again later.';
      case AuthExceptionType.networkError:
        return 'Network error. Please check your connection and try again.';
      case AuthExceptionType.cancelled:
        return 'Sign-in was cancelled.';
      case AuthExceptionType.unknown:
        return 'An unexpected error occurred. Please try again.';
    }
  }

  @override
  String toString() => 'AuthException($type): $message';
}
