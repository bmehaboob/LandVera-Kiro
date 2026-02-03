import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../region/region_preference.dart';
import '../region/region_features.dart';
import '../region/region_cache_invalidator.dart';

/// Provider for SharedPreferences instance
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope',
  );
});

/// Provider for User Hive box
final userBoxProvider = Provider<Box<dynamic>>((ref) {
  throw UnimplementedError(
    'userBoxProvider must be overridden in ProviderScope',
  );
});

/// Provider for Hive boxes - will be overridden with actual boxes
final hiveBoxProvider = Provider.family<Box<dynamic>, String>((ref, boxName) {
  throw UnimplementedError(
    'hiveBoxProvider must be overridden in ProviderScope',
  );
});

/// Provider for connectivity status stream
final connectivityStreamProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

/// Provider for current connectivity status
final isOnlineProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityStreamProvider);
  return connectivity.when(
    data: (results) => !results.contains(ConnectivityResult.none),
    loading: () => true,
    error: (_, __) => true,
  );
});

/// Provider for Dio HTTP client
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );
  
  // Add interceptors for logging, auth, etc.
  dio.interceptors.add(
    LogInterceptor(
      requestBody: true,
      responseBody: true,
    ),
  );
  
  return dio;
});

/// Provider for region preference service
final regionPreferenceServiceProvider = Provider<RegionPreferenceService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return RegionPreferenceService(SharedPreferencesAdapter(prefs));
});

/// Provider for current region preference
final currentRegionProvider = FutureProvider<RegionPreference>((ref) async {
  final service = ref.watch(regionPreferenceServiceProvider);
  return service.loadRegion();
});

/// Provider for region features based on current region
final regionFeaturesProvider = FutureProvider<RegionFeatures>((ref) async {
  final region = await ref.watch(currentRegionProvider.future);
  return RegionFeatures.forRegion(region);
});

/// Provider to check if this is first launch (region not selected)
final isFirstLaunchProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(regionPreferenceServiceProvider);
  return service.isFirstLaunch();
});

/// Notifier for region changes with cache invalidation
class RegionNotifier extends StateNotifier<AsyncValue<RegionPreference>> {
  final RegionPreferenceService _service;

  RegionNotifier(this._service) : super(const AsyncValue.loading()) {
    _loadRegion();
  }

  Future<void> _loadRegion() async {
    try {
      final region = await _service.loadRegion();
      state = AsyncValue.data(region);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Change region and invalidate cache
  Future<void> changeRegion(RegionPreference newRegion) async {
    try {
      // Invalidate region-specific cache before changing region
      await RegionCacheInvalidator.invalidateRegionCache();
      
      // Save new region preference
      await _service.saveRegion(newRegion);
      
      // Update state
      state = AsyncValue.data(newRegion);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

/// Provider for region state with change capability
final regionNotifierProvider =
    StateNotifierProvider<RegionNotifier, AsyncValue<RegionPreference>>((ref) {
  final service = ref.watch(regionPreferenceServiceProvider);
  return RegionNotifier(service);
});
