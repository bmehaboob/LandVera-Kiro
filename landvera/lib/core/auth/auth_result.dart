import '../models/user.dart';
import 'auth_exception.dart';

/// Result of an authentication operation
class AuthResult {
  /// Whether the authentication was successful
  final bool success;

  /// The authenticated user (null if authentication failed)
  final User? user;

  /// Error message if authentication failed
  final String? errorMessage;

  /// The exception that caused the failure (if any)
  final AuthException? exception;

  const AuthResult._({
    required this.success,
    this.user,
    this.errorMessage,
    this.exception,
  });

  /// Creates a successful authentication result
  factory AuthResult.success(User user) => AuthResult._(
        success: true,
        user: user,
      );

  /// Creates a failed authentication result
  factory AuthResult.failure(String errorMessage, [AuthException? exception]) =>
      AuthResult._(
        success: false,
        errorMessage: errorMessage,
        exception: exception,
      );

  /// Creates a failed authentication result from an exception
  factory AuthResult.fromException(AuthException exception) => AuthResult._(
        success: false,
        errorMessage: exception.message,
        exception: exception,
      );

  @override
  String toString() => success
      ? 'AuthResult.success(user: ${user?.userId})'
      : 'AuthResult.failure(error: $errorMessage)';
}
