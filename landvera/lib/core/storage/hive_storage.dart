import 'package:hive_flutter/hive_flutter.dart';

import '../models/user.dart';
import '../models/plot.dart';
import '../models/listing.dart';

/// Hive box names
class HiveBoxes {
  static const String user = 'user_box';
  static const String plots = 'plots_box';
  static const String rates = 'rates_box';
  static const String favorites = 'favorites_box';
  static const String searchHistory = 'search_history_box';
  static const String syncQueue = 'sync_queue_box';
  static const String cache = 'cache_box';
}

/// Hive storage initialization and management
class HiveStorage {
  static bool _isInitialized = false;

  /// Initialize Hive and register all type adapters
  static Future<void> initialize() async {
    if (_isInitialized) return;

    await Hive.initFlutter();
    
    _registerAdapters();
    
    _isInitialized = true;
  }

  /// Register all Hive type adapters
  static void _registerAdapters() {
    // User-related adapters (Type IDs 0-5)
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

    // Plot-related adapters (Type IDs 10-11)
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(PlotTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(11)) {
      Hive.registerAdapter(PlotAdapter());
    }

    // Listing-related adapters (Type IDs 20-23)
    if (!Hive.isAdapterRegistered(20)) {
      Hive.registerAdapter(PropertyTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(21)) {
      Hive.registerAdapter(ListingStatusAdapter());
    }
    if (!Hive.isAdapterRegistered(22)) {
      Hive.registerAdapter(SellerInfoAdapter());
    }
    if (!Hive.isAdapterRegistered(23)) {
      Hive.registerAdapter(ListingAdapter());
    }
  }

  /// Open a Hive box with the given name
  static Future<Box<T>> openBox<T>(String boxName) async {
    if (!Hive.isBoxOpen(boxName)) {
      return Hive.openBox<T>(boxName);
    }
    return Hive.box<T>(boxName);
  }

  /// Get an already opened box
  static Box<T> getBox<T>(String boxName) => Hive.box<T>(boxName);

  /// Close all open boxes
  static Future<void> closeAllBoxes() async {
    await Hive.close();
  }

  /// Clear all data from all boxes
  static Future<void> clearAllData() async {
    final boxNames = [
      HiveBoxes.user,
      HiveBoxes.plots,
      HiveBoxes.rates,
      HiveBoxes.favorites,
      HiveBoxes.searchHistory,
      HiveBoxes.syncQueue,
      HiveBoxes.cache,
    ];

    for (final boxName in boxNames) {
      if (Hive.isBoxOpen(boxName)) {
        await Hive.box<dynamic>(boxName).clear();
      }
    }
  }

  /// Delete a specific box
  static Future<void> deleteBox(String boxName) async {
    if (Hive.isBoxOpen(boxName)) {
      await Hive.box<dynamic>(boxName).close();
    }
    await Hive.deleteBoxFromDisk(boxName);
  }

  /// Get the User box for authentication
  static Future<Box<User>> getUserBox() async {
    return openBox<User>(HiveBoxes.user);
  }

  /// Get the Plots box
  static Future<Box<Plot>> getPlotsBox() async {
    return openBox<Plot>(HiveBoxes.plots);
  }

  /// Get the Listings box (for favorites)
  static Future<Box<Listing>> getListingsBox() async {
    return openBox<Listing>(HiveBoxes.favorites);
  }
}
