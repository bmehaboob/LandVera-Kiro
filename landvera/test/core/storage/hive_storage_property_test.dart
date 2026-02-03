import 'dart:io';

import 'package:glados/glados.dart';
import 'package:hive/hive.dart';
import 'package:landvera/core/models/user.dart';

/// Custom generators for LandVera domain models
extension AnyLandVera on Any {
  /// Generator for Language enum
  Generator<Language> get language => choose(Language.values);

  /// Generator for ThemeMode enum
  Generator<ThemeMode> get themeMode => choose(ThemeMode.values);

  /// Generator for SubscriptionStatus enum
  Generator<SubscriptionStatus> get subscriptionStatusGen =>
      choose(SubscriptionStatus.values);

  /// Generator for UserRole enum
  Generator<UserRole> get userRole => choose(UserRole.values);

  /// Generator for non-empty alphanumeric strings (for IDs and emails)
  Generator<String> get nonEmptyAlphanumeric => any.nonEmptyLetterOrDigits;

  /// Generator for nullable String using either
  Generator<String?> get nullableString => any.either(
        any.nonEmptyAlphanumeric,
        any.null_,
      );

  /// Generator for email-like strings
  Generator<String> get emailString => any.combine2(
        any.nonEmptyAlphanumeric,
        any.nonEmptyAlphanumeric,
        (local, domain) => '$local@$domain.com',
      );

  /// Generator for UserPreferences
  Generator<UserPreferences> get userPreferences => any.combine5(
        any.language,
        any.bool,
        any.bool,
        any.themeMode,
        any.nullableString,
        (language, pushNotifications, emailNotifications, theme, defaultRegion) {
          return UserPreferences(
            language: language,
            pushNotifications: pushNotifications,
            emailNotifications: emailNotifications,
            theme: theme,
            defaultRegion: defaultRegion,
          );
        },
      );

  /// Generator for User model using combine10
  Generator<User> get user => any.combine10(
        any.nonEmptyAlphanumeric, // userId
        any.emailString, // email
        any.nonEmptyAlphanumeric, // displayName
        any.nullableString, // phone
        any.nullableString, // photoUrl
        any.userPreferences, // preferences
        any.subscriptionStatusGen, // subscriptionStatus
        any.userRole, // role
        any.dateTimeAfterEpoch, // createdAt
        any.dateTimeAfterEpoch, // updatedAt
        (userId, email, displayName, phone, photoUrl, preferences,
            subscriptionStatus, role, createdAt, updatedAt) {
          return User(
            userId: userId,
            email: email,
            displayName: displayName,
            phone: phone,
            photoUrl: photoUrl,
            preferences: preferences,
            subscriptionStatus: subscriptionStatus,
            subscriptionExpiry: null,
            role: role,
            createdAt: createdAt,
            updatedAt: updatedAt,
          );
        },
      );
}

void main() {
  late Directory tempDir;

  setUpAll(() async {
    // Create a temporary directory for Hive
    tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);

    // Register type adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(SubscriptionStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserRoleAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(LanguageAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(ThemeModeAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(UserPreferencesAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(UserAdapter());
    }
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('Property 14: Cache Round-Trip Preserves Data', () {
    // Feature: landvera-platform, Property 14: Cache Round-Trip Preserves Data
    // Validates: Requirements 5.7, 10.1, 10.4
    //
    // For any cacheable data (plots, rates, searches, favorites),
    // caching the data and then retrieving it shall produce data
    // equivalent to the original.

    Glados(any.userPreferences).test(
      'UserPreferences round-trip: caching and retrieving preserves data',
      (preferences) async {
        final box = await Hive.openBox<UserPreferences>('test_preferences_box');

        try {
          // Cache the data
          await box.put('test_key', preferences);

          // Retrieve the data
          final retrieved = box.get('test_key');

          // Verify round-trip preserves data
          expect(retrieved, isNotNull);
          expect(retrieved, equals(preferences));
          expect(retrieved!.language, equals(preferences.language));
          expect(
              retrieved.pushNotifications, equals(preferences.pushNotifications));
          expect(retrieved.emailNotifications,
              equals(preferences.emailNotifications));
          expect(retrieved.theme, equals(preferences.theme));
          expect(retrieved.defaultRegion, equals(preferences.defaultRegion));
        } finally {
          await box.clear();
          await box.close();
        }
      },
    );

    Glados(any.user).test(
      'User round-trip: caching and retrieving preserves data',
      (user) async {
        final box = await Hive.openBox<User>('test_user_box');

        try {
          // Cache the data
          await box.put(user.userId, user);

          // Retrieve the data
          final retrieved = box.get(user.userId);

          // Verify round-trip preserves data
          expect(retrieved, isNotNull);
          expect(retrieved!.userId, equals(user.userId));
          expect(retrieved.email, equals(user.email));
          expect(retrieved.displayName, equals(user.displayName));
          expect(retrieved.phone, equals(user.phone));
          expect(retrieved.photoUrl, equals(user.photoUrl));
          expect(retrieved.preferences, equals(user.preferences));
          expect(
              retrieved.subscriptionStatus, equals(user.subscriptionStatus));
          expect(retrieved.role, equals(user.role));
        } finally {
          await box.clear();
          await box.close();
        }
      },
    );

    Glados(any.list(any.nonEmptyLetterOrDigits)).test(
      'Search history round-trip: caching list of strings preserves data',
      (searchHistory) async {
        final box = await Hive.openBox<List<String>>('test_search_history_box');

        try {
          // Cache the data
          await box.put('history', searchHistory);

          // Retrieve the data
          final retrieved = box.get('history');

          // Verify round-trip preserves data
          expect(retrieved, isNotNull);
          expect(retrieved!.length, equals(searchHistory.length));
          for (var i = 0; i < searchHistory.length; i++) {
            expect(retrieved[i], equals(searchHistory[i]));
          }
        } finally {
          await box.clear();
          await box.close();
        }
      },
    );

    Glados(any.list(any.nonEmptyLetterOrDigits)).test(
      'Favorites round-trip: caching list of IDs preserves data',
      (favoriteIds) async {
        final box = await Hive.openBox<List<String>>('test_favorites_box');

        try {
          // Cache the data
          await box.put('favorites', favoriteIds);

          // Retrieve the data
          final retrieved = box.get('favorites');

          // Verify round-trip preserves data
          expect(retrieved, isNotNull);
          expect(retrieved!.length, equals(favoriteIds.length));
          for (var i = 0; i < favoriteIds.length; i++) {
            expect(retrieved[i], equals(favoriteIds[i]));
          }
        } finally {
          await box.clear();
          await box.close();
        }
      },
    );
  });
}
