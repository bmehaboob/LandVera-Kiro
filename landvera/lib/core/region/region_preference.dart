import 'package:equatable/equatable.dart';

/// Supported regions in LandVera
enum RegionPreference {
  amaravati,
  panIndia,
}

/// Extension for RegionPreference to get display name
extension RegionPreferenceExt on RegionPreference {
  String get displayName {
    switch (this) {
      case RegionPreference.amaravati:
        return 'Amaravati';
      case RegionPreference.panIndia:
        return 'Pan-India';
    }
  }

  String get description {
    switch (this) {
      case RegionPreference.amaravati:
        return 'Detailed plot database with boundaries';
      case RegionPreference.panIndia:
        return 'User-submitted listings mode';
    }
  }

  /// Convert to string for storage
  String toStorageString() => name;

  /// Parse from storage string
  static RegionPreference fromStorageString(String value) {
    return RegionPreference.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RegionPreference.panIndia,
    );
  }
}

/// Region preference storage service
class RegionPreferenceService extends Equatable {
  static const String _storageKey = 'region_preference';
  static const String _firstLaunchKey = 'region_first_launch';

  final SharedPreferencesInterface _storage;

  const RegionPreferenceService(this._storage);

  /// Save region preference
  Future<void> saveRegion(RegionPreference region) async {
    await _storage.setString(_storageKey, region.toStorageString());
    await _storage.setBool(_firstLaunchKey, false);
  }

  /// Load region preference
  Future<RegionPreference> loadRegion() async {
    final stored = _storage.getString(_storageKey);
    if (stored == null) {
      return RegionPreference.panIndia;
    }
    return RegionPreferenceExt.fromStorageString(stored);
  }

  /// Check if this is first launch (region not yet selected)
  Future<bool> isFirstLaunch() async {
    return _storage.getBool(_firstLaunchKey) ?? true;
  }

  /// Clear region preference (for testing or reset)
  Future<void> clearRegion() async {
    await _storage.remove(_storageKey);
    await _storage.remove(_firstLaunchKey);
  }

  @override
  List<Object?> get props => [_storage];
}

/// Interface for SharedPreferences to allow testing
abstract class SharedPreferencesInterface {
  String? getString(String key);
  Future<bool> setString(String key, String value);
  bool? getBool(String key);
  Future<bool> setBool(String key, bool value);
  Future<bool> remove(String key);
}

/// Adapter for SharedPreferences to implement the interface
class SharedPreferencesAdapter implements SharedPreferencesInterface {
  final dynamic _prefs;

  SharedPreferencesAdapter(this._prefs);

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  Future<bool> setBool(String key, bool value) =>
      _prefs.setBool(key, value);

  @override
  Future<bool> remove(String key) => _prefs.remove(key);
}
