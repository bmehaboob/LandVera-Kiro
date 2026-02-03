import 'package:glados/glados.dart';
import 'package:landvera/core/auth/auth_result.dart';
import 'package:landvera/core/auth/auth_exception.dart';

/// Custom generators for Auth failure scenarios
extension AnyAuthFailure on Any {
  /// Generator for AuthExceptionType enum
  Generator<AuthExceptionType> get authExceptionTypeGen =>
      choose(AuthExceptionType.values);

  /// Generator for non-empty error messages
  Generator<String> get errorMessageGen => any.choose([
        'Invalid credentials provided. Please check and try again.',
        'No account found with these credentials.',
        'This account has been disabled. Please contact support.',
        'An account already exists with this email.',
        'Invalid phone number format. Please enter a valid number.',
        'Invalid verification code. Please check and try again.',
        'Verification code has expired. Please request a new one.',
        'Too many attempts. Please try again later.',
        'Network error. Please check your connection and try again.',
        'Sign-in was cancelled.',
        'An unexpected error occurred. Please try again.',
      ]);

  /// Generator for Firebase error codes
  Generator<String> get firebaseErrorCodeGen => any.choose([
        'invalid-credential',
        'wrong-password',
        'invalid-verification-code',
        'user-not-found',
        'user-disabled',
        'email-already-in-use',
        'invalid-phone-number',
        'invalid-verification-id',
        'session-expired',
        'too-many-requests',
        'network-request-failed',
        'cancelled',
        'popup-closed-by-user',
        'unknown-error',
      ]);

  /// Generator for AuthException
  Generator<AuthException> get authExceptionGen => any.combine2(
        any.authExceptionTypeGen,
        any.errorMessageGen,
        (type, message) => AuthException(
          type: type,
          message: message,
        ),
      );

  /// Generator for AuthException from Firebase code
  Generator<AuthException> get firebaseAuthExceptionGen =>
      any.firebaseErrorCodeGen.map(
        (code) => AuthException.fromFirebaseCode(code),
      );

  /// Generator for failed AuthResult with error message
  Generator<AuthResult> get failedAuthResultGen => any.errorMessageGen.map(
        (message) => AuthResult.failure(message),
      );

  /// Generator for failed AuthResult from exception
  Generator<AuthResult> get failedAuthResultFromExceptionGen =>
      any.authExceptionGen.map(
        (exception) => AuthResult.fromException(exception),
      );

  /// Generator for failed AuthResult with both message and exception
  Generator<AuthResult> get failedAuthResultWithExceptionGen => any.combine2(
        any.errorMessageGen,
        any.authExceptionGen,
        (message, exception) => AuthResult.failure(message, exception),
      );
}

void main() {
  group('Property 2: Auth Failure Returns Descriptive Error', () {
    // Feature: landvera-platform, Property 2: Auth Failure Returns Descriptive Error
    // Validates: Requirements 1.4
    //
    // For any authentication failure scenario, the Auth_Service shall return
    // an AuthResult with success=false and a non-empty errorMessage describing
    // the failure.

    group('Failed AuthResult Properties', () {
      Glados(any.failedAuthResultGen).test(
        'failed auth result has success=false',
        (authResult) {
          expect(authResult.success, isFalse);
        },
      );

      Glados(any.failedAuthResultGen).test(
        'failed auth result has null user',
        (authResult) {
          expect(authResult.user, isNull);
        },
      );

      Glados(any.failedAuthResultGen).test(
        'failed auth result has non-null error message',
        (authResult) {
          expect(authResult.errorMessage, isNotNull);
        },
      );

      Glados(any.failedAuthResultGen).test(
        'failed auth result has non-empty error message',
        (authResult) {
          expect(authResult.errorMessage, isNotEmpty);
        },
      );
    });

    group('Failed AuthResult from Exception', () {
      Glados(any.failedAuthResultFromExceptionGen).test(
        'auth result from exception has success=false',
        (authResult) {
          expect(authResult.success, isFalse);
        },
      );

      Glados(any.failedAuthResultFromExceptionGen).test(
        'auth result from exception has null user',
        (authResult) {
          expect(authResult.user, isNull);
        },
      );

      Glados(any.failedAuthResultFromExceptionGen).test(
        'auth result from exception has non-empty error message',
        (authResult) {
          expect(authResult.errorMessage, isNotNull);
          expect(authResult.errorMessage, isNotEmpty);
        },
      );

      Glados(any.failedAuthResultFromExceptionGen).test(
        'auth result from exception preserves exception reference',
        (authResult) {
          expect(authResult.exception, isNotNull);
        },
      );

      Glados(any.failedAuthResultFromExceptionGen).test(
        'auth result error message matches exception message',
        (authResult) {
          expect(authResult.errorMessage, equals(authResult.exception!.message));
        },
      );
    });

    group('AuthException Properties', () {
      Glados(any.authExceptionGen).test(
        'auth exception has non-empty message',
        (exception) {
          expect(exception.message, isNotNull);
          expect(exception.message, isNotEmpty);
        },
      );

      Glados(any.authExceptionGen).test(
        'auth exception has valid type',
        (exception) {
          expect(exception.type, isNotNull);
          expect(AuthExceptionType.values, contains(exception.type));
        },
      );

      Glados(any.firebaseAuthExceptionGen).test(
        'firebase auth exception has descriptive message',
        (exception) {
          expect(exception.message, isNotNull);
          expect(exception.message, isNotEmpty);
          // Message should be user-friendly, not a raw error code
          expect(exception.message.length, greaterThan(10));
        },
      );

      Glados(any.firebaseAuthExceptionGen).test(
        'firebase auth exception preserves original code',
        (exception) {
          expect(exception.code, isNotNull);
          expect(exception.code, isNotEmpty);
        },
      );
    });

    group('Combined Auth Failure Properties', () {
      Glados(any.failedAuthResultWithExceptionGen).test(
        'failed auth result with exception: all failure indicators present',
        (authResult) {
          // Combined property test verifying all failure indicators
          expect(authResult.success, isFalse);
          expect(authResult.user, isNull);
          expect(authResult.errorMessage, isNotNull);
          expect(authResult.errorMessage, isNotEmpty);
        },
      );

      Glados(any.firebaseAuthExceptionGen).test(
        'firebase exception maps to appropriate error type and message',
        (exception) {
          // Verify exception has all required fields
          expect(exception.type, isNotNull);
          expect(exception.message, isNotNull);
          expect(exception.message, isNotEmpty);
          expect(exception.code, isNotNull);

          // Create AuthResult from exception and verify
          final authResult = AuthResult.fromException(exception);
          expect(authResult.success, isFalse);
          expect(authResult.user, isNull);
          expect(authResult.errorMessage, equals(exception.message));
          expect(authResult.exception, equals(exception));
        },
      );
    });
  });
}
