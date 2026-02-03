import 'package:hive_flutter/hive_flutter.dart';
import '../storage/hive_storage.dart';

/// Manages cache invalidation when region changes
class RegionCacheInvalidator {
  /// Clear all region-specific cached data
  /// This includes plots, rates, listings, favorites, and search history
  static Future<void> invalidateRegionCache() async {
    try {
      // Clear plots cache
      if (Hive.isBoxOpen(HiveBoxes.plots)) {
        await Hive.box<dynamic>(HiveBoxes.plots).clear();
      }

      // Clear rates cache
      if (Hive.isBoxOpen(HiveBoxes.rates)) {
        await Hive.box<dynamic>(HiveBoxes.rates).clear();
      }

      // Clear favorites cache
      if (Hive.isBoxOpen(HiveBoxes.favorites)) {
        await Hive.box<dynamic>(HiveBoxes.favorites).clear();
      }

      // Clear search history
      if (Hive.isBoxOpen(HiveBoxes.searchHistory)) {
        await Hive.box<dynamic>(HiveBoxes.searchHistory).clear();
      }

      // Clear general cache
      if (Hive.isBoxOpen(HiveBoxes.cache)) {
        await Hive.box<dynamic>(HiveBoxes.cache).clear();
      }

      // Note: We do NOT clear the sync queue as pending actions should be preserved
      // Note: We do NOT clear user data as it's not region-specific
    } catch (e) {
      // Log error but don't throw - cache invalidation should not crash the app
      print('Error invalidating region cache: $e');
    }
  }

  /// Clear a specific cache box
  static Future<void> clearCacheBox(String boxName) async {
    try {
      if (Hive.isBoxOpen(boxName)) {
        await Hive.box<dynamic>(boxName).clear();
      }
    } catch (e) {
      print('Error clearing cache box $boxName: $e');
    }
  }

  /// Get list of region-specific cache boxes
  static List<String> getRegionSpecificBoxes() {
    return [
      HiveBoxes.plots,
      HiveBoxes.rates,
      HiveBoxes.favorites,
      HiveBoxes.searchHistory,
      HiveBoxes.cache,
    ];
  }
}
