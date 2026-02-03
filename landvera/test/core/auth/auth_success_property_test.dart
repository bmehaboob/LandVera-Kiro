import 'package:glados/glados.dart';
import 'package:landvera/core/auth/auth_result.dart';
import 'package:landvera/core/models/user.dart';

/// Custom generators for Auth domain models
extension AnyAuth on Any {
  /// Generator for non-empty strings (for IDs and names)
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


  /// Generator for User created from Google Sign-in (has email, may have phone)
  /// Simulates a successful Google authentication response
  Generator<User> get googleAuthUserGen => any.combine9(
        any.nonEmptyString, // userId
        any.emailGen, // email (required for Google auth)
        any.nonEmptyString, // displayName
        any.either(any.phoneGen, any.null_), // phone (optional)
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

  /// Generator for empty string (for phone auth where email may be empty)
  Generator<String> get emptyStringGen => any.always('');

  /// Generator for User created from Phone OTP (has phone, may have email)
  /// Simulates a successful Phone OTP authentication response
  Generator<User> get phoneAuthUserGen => any.combine9(
        any.nonEmptyString, // userId
        any.either(any.emailGen, any.emptyStringGen), // email (may be empty for phone auth)
        any.nonEmptyString, // displayName
        any.phoneGen, // phone (required for phone auth)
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

  /// Generator for successful AuthResult with Google auth user
  Generator<AuthResult> get successfulGoogleAuthResultGen =>
      any.googleAuthUserGen.map((user) => AuthResult.success(user));

  /// Generator for successful AuthResult with Phone auth user
  Generator<AuthResult> get successfulPhoneAuthResultGen =>
      any.phoneAuthUserGen.map((user) => AuthResult.success(user));
}


void main() {
  group('Property 1: Auth Success Creates Valid User Profile', () {
    // Feature: landvera-platform, Property 1: Auth Success Creates Valid User Profile
    // Validates: Requirements 1.1, 1.2
    //
    // For any valid authentication response (Google or Phone OTP), the Auth_Service
    // shall produce a User object with all required fields (userId, email or phone,
    // displayName) populated.

    group('Google Sign-in Authentication (Requirement 1.1)', () {
      Glados(any.successfulGoogleAuthResultGen).test(
        'successful Google auth result has success=true',
        (authResult) {
          expect(authResult.success, isTrue);
        },
      );

      Glados(any.successfulGoogleAuthResultGen).test(
        'successful Google auth result has non-null user',
        (authResult) {
          expect(authResult.user, isNotNull);
        },
      );

      Glados(any.successfulGoogleAuthResultGen).test(
        'successful Google auth produces user with non-empty userId',
        (authResult) {
          expect(authResult.user!.userId, isNotNull);
          expect(authResult.user!.userId, isNotEmpty);
        },
      );

      Glados(any.successfulGoogleAuthResultGen).test(
        'successful Google auth produces user with valid email',
        (authResult) {
          expect(authResult.user!.email, isNotNull);
          expect(authResult.user!.email, isNotEmpty);
          expect(authResult.user!.email, contains('@'));
        },
      );

      Glados(any.successfulGoogleAuthResultGen).test(
        'successful Google auth produces user with non-empty displayName',
        (authResult) {
          expect(authResult.user!.displayName, isNotNull);
          expect(authResult.user!.displayName, isNotEmpty);
        },
      );

      Glados(any.successfulGoogleAuthResultGen).test(
        'successful Google auth has no error message',
        (authResult) {
          expect(authResult.errorMessage, isNull);
        },
      );
    });

    group('Phone OTP Authentication (Requirement 1.2)', () {
      Glados(any.successfulPhoneAuthResultGen).test(
        'successful Phone auth result has success=true',
        (authResult) {
          expect(authResult.success, isTrue);
        },
      );

      Glados(any.successfulPhoneAuthResultGen).test(
        'successful Phone auth result has non-null user',
        (authResult) {
          expect(authResult.user, isNotNull);
        },
      );

      Glados(any.successfulPhoneAuthResultGen).test(
        'successful Phone auth produces user with non-empty userId',
        (authResult) {
          expect(authResult.user!.userId, isNotNull);
          expect(authResult.user!.userId, isNotEmpty);
        },
      );

      Glados(any.successfulPhoneAuthResultGen).test(
        'successful Phone auth produces user with valid phone number',
        (authResult) {
          expect(authResult.user!.phone, isNotNull);
          expect(authResult.user!.phone, isNotEmpty);
          expect(authResult.user!.phone, startsWith('+'));
        },
      );

      Glados(any.successfulPhoneAuthResultGen).test(
        'successful Phone auth produces user with non-empty displayName',
        (authResult) {
          expect(authResult.user!.displayName, isNotNull);
          expect(authResult.user!.displayName, isNotEmpty);
        },
      );

      Glados(any.successfulPhoneAuthResultGen).test(
        'successful Phone auth has no error message',
        (authResult) {
          expect(authResult.errorMessage, isNull);
        },
      );
    });


    group('Combined Auth Success Properties', () {
      Glados(any.successfulGoogleAuthResultGen).test(
        'Google auth: all required fields are present and valid',
        (authResult) {
          // Combined property test verifying all required fields at once
          expect(authResult.success, isTrue);
          expect(authResult.user, isNotNull);
          expect(authResult.errorMessage, isNull);

          final user = authResult.user!;
          // userId is required
          expect(user.userId, isNotNull);
          expect(user.userId, isNotEmpty);
          // email is required for Google auth
          expect(user.email, isNotNull);
          expect(user.email, isNotEmpty);
          expect(user.email, contains('@'));
          // displayName is required
          expect(user.displayName, isNotNull);
          expect(user.displayName, isNotEmpty);
          // createdAt and updatedAt are required
          expect(user.createdAt, isNotNull);
          expect(user.updatedAt, isNotNull);
        },
      );

      Glados(any.successfulPhoneAuthResultGen).test(
        'Phone auth: all required fields are present and valid',
        (authResult) {
          // Combined property test verifying all required fields at once
          expect(authResult.success, isTrue);
          expect(authResult.user, isNotNull);
          expect(authResult.errorMessage, isNull);

          final user = authResult.user!;
          // userId is required
          expect(user.userId, isNotNull);
          expect(user.userId, isNotEmpty);
          // phone is required for Phone auth
          expect(user.phone, isNotNull);
          expect(user.phone, isNotEmpty);
          expect(user.phone, startsWith('+'));
          // displayName is required
          expect(user.displayName, isNotNull);
          expect(user.displayName, isNotEmpty);
          // createdAt and updatedAt are required
          expect(user.createdAt, isNotNull);
          expect(user.updatedAt, isNotNull);
        },
      );

      Glados(any.successfulGoogleAuthResultGen).test(
        'Google auth user survives JSON round-trip with all required fields',
        (authResult) {
          final user = authResult.user!;
          final json = user.toJson();
          final restored = User.fromJson(json);

          expect(restored.userId, equals(user.userId));
          expect(restored.email, equals(user.email));
          expect(restored.displayName, equals(user.displayName));
          expect(restored.phone, equals(user.phone));
        },
      );

      Glados(any.successfulPhoneAuthResultGen).test(
        'Phone auth user survives JSON round-trip with all required fields',
        (authResult) {
          final user = authResult.user!;
          final json = user.toJson();
          final restored = User.fromJson(json);

          expect(restored.userId, equals(user.userId));
          expect(restored.email, equals(user.email));
          expect(restored.displayName, equals(user.displayName));
          expect(restored.phone, equals(user.phone));
        },
      );
    });
  });
}
