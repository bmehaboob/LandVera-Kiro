import 'package:test/test.dart';
import 'package:landvera/core/region/region_preference.dart';

void main() {
  group('Region Preference Property Tests', () {
    /// Property 5: Region Preference Round-Trip
    /// For any valid region selection, saving the preference and then loading it
    /// shall return the same region value.
    /// **Validates: Requirements 2.4**
    test('Property 5: Region Preference Round-Trip', () {
      // Test all region preferences
      for (final region in RegionPreference.values) {
        // Convert to storage string and back
        final storageString = region.toStorageString();
        final restored = RegionPreferenceExt.fromStorageString(storageString);

        // Verify round-trip preserves the value
        expect(restored, equals(region));
      }
    });

    /// Additional test: Verify all regions have valid display names
    test('All regions have non-empty display names', () {
      for (final region in RegionPreference.values) {
        expect(region.displayName, isNotEmpty);
        expect(region.displayName.length, greaterThan(0));
      }
    });

    /// Additional test: Verify all regions have descriptions
    test('All regions have non-empty descriptions', () {
      for (final region in RegionPreference.values) {
        expect(region.description, isNotEmpty);
        expect(region.description.length, greaterThan(0));
      }
    });

    /// Additional test: Verify storage string parsing handles invalid values
    test('Invalid storage strings default to Pan-India', () {
      final restored = RegionPreferenceExt.fromStorageString('invalid_region');
      expect(restored, equals(RegionPreference.panIndia));
    });

    /// Additional test: Verify all enum values can be converted to storage strings
    test('All regions can be converted to storage strings', () {
      for (final region in RegionPreference.values) {
        final storageString = region.toStorageString();
        expect(storageString, isNotEmpty);
        expect(storageString, equals(region.name));
      }
    });
  });
}
