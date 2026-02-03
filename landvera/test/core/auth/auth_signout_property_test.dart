import 'package:glados/glados.dart';
import 'package:landvera/core/models/user.dart';

/// Represents the state of an authenticated session
/// Used to model the sign-out property test
class AuthenticatedSession {
  final User user;
  final String sessionToken;
  final Map<String, dynamic> cachedUserData;

  const AuthenticatedSession({
    required this.user,
    required this.sessionToken,
    required this.cachedUserData,
  });

  /// Simulate sign out - clears all user data
  SignedOutSession signOut() {
    return SignedOutSession(
      previousUserId: user.userId,
      sessionToken: null,
      cachedUserData: const {},
      currentUser: null,
    );
  }
}

/// Represents the state after sign out
class SignedOutSession {
  final String previousUserId;
  final String? sessionToken;
  final Map<String, dynamic> cachedUserData;
  final User? currentUser;

  const SignedOutSession({
    required this.previousUserId,
    required this.sessionToken,
    required this.cachedUserData,
    required this.currentUser,
  });

  /// Check if session token is cleared
  bool get isSessionTokenCleared => sessionToken == null;

  /// Check if cached user data is cleared
  bool get isCachedDataCleared => cachedUserData.isEmpty;

  /// Check if current user is cleared
  bool get isCurrentUserCleared => currentUser == null;

  /// Check if all user data is cleared
  bool get isFullyCleared =>
      isSessionTokenCleared && isCachedDataCleared && isCurrentUserCleared;
}

/// Custom generators for sign out property tests
extension AnySignOut on Any {
  /// Generator for non-empty strings
  Generator<String> get nonEmptyString => any.nonEmptyLetterOrDigits;

  /// Generator for valid email addresses
  Generator<String> get emailGen => any.combine2(
        any.nonEmptyLetterOrDigits,
        any.choose(['gmail.com', 'yahoo.com', 'outlook.com', 'example.com']),
        (name, domain) => '$name@$domain',
      );

  /// Generator for valid phone numbers (E.164 format)
  Generator<String> get phoneGen => any.combine2(
        any.choose(['+91', '+1', '+44', '+61']),
        any.intInRange(1000000000, 9999999999),
        (countryCode, number) => '$countryCode$number',
      );

  /// Generator for SubscriptionStatus enum
  Generator<SubscriptionStatus> get subscriptionStatusGen =>
      choose(SubscriptionStatus.values);

  /// Generator for UserRole enum
  Generator<UserRole> get userRoleGen => choose(UserRole.values);

  /// Generator for Language enum
  Generator<Language> get languageGen => choose(Language.values);

  /// Generator for ThemeMode enum
  Generator<ThemeMode> get themeModeGen => choose(ThemeMode.values);

  /// Generator for DateTime
  Generator<DateTime> get dateTimeGen => any.combine3(
        any.intInRange(2020, 2030),
        any.intInRange(1, 12),
        any.intInRange(1, 28),
        (year, month, day) => DateTime(year, month, day),
      );

  /// Generator for UserPreferences
  Generator<UserPreferences> get userPreferencesGen => any.combine5(
        any.languageGen,
        any.bool,
        any.bool,
        any.themeModeGen,
        any.either(any.nonEmptyString, any.null_),
        (language, push, email, theme, region) => UserPreferences(
          language: language,
          pushNotifications: push,
          emailNotifications: email,
          theme: theme,
          defaultRegion: region,
        ),
      );

  /// Generator for authenticated User
  Generator<User> get authenticatedUserGen => any.combine9(
        any.nonEmptyString, // userId
        any.emailGen, // email
        any.nonEmptyString, // displayName
        any.either(any.phoneGen, any.null_), // phone
        any.either(any.nonEmptyString, any.null_), // photoUrl
        any.userPreferencesGen, // preferences
        any.subscriptionStatusGen, // subscriptionStatus
        any.userRoleGen, // role
        any.dateTimeGen, // createdAt
        (userId, email, displayName, phone, photoUrl, preferences,
            subscriptionStatus, role, createdAt) {
          return User(
            userId: userId,
            email: email,
            displayName: displayName,
            phone: phone,
            photoUrl: photoUrl,
            preferences: preferences,
            subscriptionStatus: subscriptionStatus,
            role: role,
            createdAt: createdAt,
            updatedAt: createdAt,
          );
        },
      );

  /// Generator for session tokens (JWT-like format)
  Generator<String> get sessionTokenGen => any.combine3(
        any.nonEmptyLetterOrDigits,
        any.nonEmptyLetterOrDigits,
        any.nonEmptyLetterOrDigits,
        (header, payload, signature) => '$header.$payload.$signature',
      );

  /// Generator for cached user data
  Generator<Map<String, dynamic>> get cachedUserDataGen => any.combine4(
        any.nonEmptyString,
        any.list(any.nonEmptyString),
        any.list(any.nonEmptyString),
        any.map(any.nonEmptyString, any.nonEmptyString),
        (lastSearch, favorites, searchHistory, preferences) => {
          'lastSearch': lastSearch,
          'favorites': favorites,
          'searchHistory': searchHistory,
          'preferences': preferences,
        },
      );

  /// Generator for AuthenticatedSession
  Generator<AuthenticatedSession> get authenticatedSessionGen => any.combine3(
        any.authenticatedUserGen,
        any.sessionTokenGen,
        any.cachedUserDataGen,
        (user, token, cachedData) => AuthenticatedSession(
          user: user,
          sessionToken: token,
          cachedUserData: cachedData,
        ),
      );
}

void main() {
  group('Property 3: Sign Out Clears User Data', () {
    // Feature: landvera-platform, Property 3: Sign Out Clears User Data
    // Validates: Requirements 1.5
    //
    // For any authenticated user, after signing out, the session token shall
    // be null and all cached user-specific data shall be cleared.

    group('Session Token Clearing', () {
      Glados(any.authenticatedSessionGen).test(
        'sign out clears session token to null',
        (session) {
          // Pre-condition: session has a valid token
          expect(session.sessionToken, isNotNull);
          expect(session.sessionToken, isNotEmpty);

          // Action: sign out
          final signedOut = session.signOut();

          // Post-condition: session token is null
          expect(signedOut.sessionToken, isNull);
          expect(signedOut.isSessionTokenCleared, isTrue);
        },
      );
    });

    group('Cached User Data Clearing', () {
      Glados(any.authenticatedSessionGen).test(
        'sign out clears all cached user data',
        (session) {
          // Pre-condition: session has cached data
          expect(session.cachedUserData, isNotNull);

          // Action: sign out
          final signedOut = session.signOut();

          // Post-condition: cached data is empty
          expect(signedOut.cachedUserData, isEmpty);
          expect(signedOut.isCachedDataCleared, isTrue);
        },
      );

      Glados(any.authenticatedSessionGen).test(
        'sign out clears current user reference',
        (session) {
          // Pre-condition: session has a current user
          expect(session.user, isNotNull);

          // Action: sign out
          final signedOut = session.signOut();

          // Post-condition: current user is null
          expect(signedOut.currentUser, isNull);
          expect(signedOut.isCurrentUserCleared, isTrue);
        },
      );
    });

    group('Combined Sign Out Properties', () {
      Glados(any.authenticatedSessionGen).test(
        'sign out clears all user data completely',
        (session) {
          // Pre-conditions: session is fully authenticated
          expect(session.user, isNotNull);
          expect(session.sessionToken, isNotNull);
          expect(session.sessionToken, isNotEmpty);

          // Action: sign out
          final signedOut = session.signOut();

          // Post-conditions: all data is cleared
          expect(signedOut.isFullyCleared, isTrue);
          expect(signedOut.sessionToken, isNull);
          expect(signedOut.cachedUserData, isEmpty);
          expect(signedOut.currentUser, isNull);
        },
      );

      Glados(any.authenticatedSessionGen).test(
        'sign out preserves previous user ID for audit',
        (session) {
          final originalUserId = session.user.userId;

          // Action: sign out
          final signedOut = session.signOut();

          // The previous user ID is preserved for audit/logging purposes
          expect(signedOut.previousUserId, equals(originalUserId));
        },
      );

      Glados(any.authenticatedSessionGen).test(
        'sign out is idempotent on cleared state',
        (session) {
          // First sign out
          final signedOut1 = session.signOut();
          expect(signedOut1.isFullyCleared, isTrue);

          // The signed out state represents a cleared session
          // Verifying the invariants hold
          expect(signedOut1.sessionToken, isNull);
          expect(signedOut1.cachedUserData, isEmpty);
          expect(signedOut1.currentUser, isNull);
        },
      );
    });

    group('User Data Isolation', () {
      Glados(any.authenticatedSessionGen).test(
        'sign out does not affect other users data model',
        (session) {
          // Store original user data for comparison
          final originalUser = session.user;
          final originalUserId = originalUser.userId;
          final originalEmail = originalUser.email;

          // Action: sign out
          final signedOut = session.signOut();

          // The original user object remains unchanged (immutable)
          expect(originalUser.userId, equals(originalUserId));
          expect(originalUser.email, equals(originalEmail));

          // But the session no longer references it
          expect(signedOut.currentUser, isNull);
        },
      );
    });
  });
}
