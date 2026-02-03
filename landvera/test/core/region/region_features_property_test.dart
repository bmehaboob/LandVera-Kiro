import 'package:test/test.dart';
import 'package:landvera/core/region/region_preference.dart';
import 'package:landvera/core/region/region_features.dart';

void main() {
  group('Region Features Property Tests', () {
    /// Property 4: Region Selection Enables Appropriate Features
    /// For any region selection (Amaravati or Pan-India), the system shall enable
    /// exactly the feature set defined for that region—Amaravati enables detailed
    /// plot boundaries, Pan-India enables user-submitted listings.
    /// **Validates: Requirements 2.2, 2.3**
    test('Property 4: Region Selection Enables Appropriate Features', () {
      // Test all region preferences
      for (final region in RegionPreference.values) {
        final features = RegionFeatures.forRegion(region);

        switch (region) {
          case RegionPreference.amaravati:
            // Amaravati should have detailed plot boundaries
            expect(features.hasDetailedPlotBoundaries, isTrue);
            // Amaravati should NOT have user-submitted listings
            expect(features.hasUserSubmittedListings, isFalse);
            // Amaravati should have government rates
            expect(features.hasGovernmentRates, isTrue);
            // Amaravati should have navigation
            expect(features.hasNavigation, isTrue);
            // Amaravati should NOT have marketplace
            expect(features.hasMarketplace, isFalse);
            // Amaravati should NOT have admin panel
            expect(features.hasAdminPanel, isFalse);
            break;

          case RegionPreference.panIndia:
            // Pan-India should NOT have detailed plot boundaries
            expect(features.hasDetailedPlotBoundaries, isFalse);
            // Pan-India should have user-submitted listings
            expect(features.hasUserSubmittedListings, isTrue);
            // Pan-India should have government rates
            expect(features.hasGovernmentRates, isTrue);
            // Pan-India should have navigation
            expect(features.hasNavigation, isTrue);
            // Pan-India should have marketplace
            expect(features.hasMarketplace, isTrue);
            // Pan-India should have admin panel
            expect(features.hasAdminPanel, isTrue);
            break;
        }
      }
    });

    /// Additional test: Verify feature checking works correctly
    test('Feature checking returns correct values for all features', () {
      final amaravatiFeatures = RegionFeatures.amaravati;

      expect(
        amaravatiFeatures.isFeatureEnabled('detailed_plot_boundaries'),
        isTrue,
      );
      expect(
        amaravatiFeatures.isFeatureEnabled('user_submitted_listings'),
        isFalse,
      );
      expect(
        amaravatiFeatures.isFeatureEnabled('government_rates'),
        isTrue,
      );
      expect(
        amaravatiFeatures.isFeatureEnabled('navigation'),
        isTrue,
      );
      expect(
        amaravatiFeatures.isFeatureEnabled('marketplace'),
        isFalse,
      );
      expect(
        amaravatiFeatures.isFeatureEnabled('admin_panel'),
        isFalse,
      );
    });

    /// Additional test: Verify Pan-India features
    test('Pan-India region has all marketplace features enabled', () {
      final panIndiaFeatures = RegionFeatures.panIndia;

      expect(panIndiaFeatures.hasUserSubmittedListings, isTrue);
      expect(panIndiaFeatures.hasMarketplace, isTrue);
      expect(panIndiaFeatures.hasAdminPanel, isTrue);
    });

    /// Additional test: Verify unknown features return false
    test('Unknown features return false', () {
      final features = RegionFeatures.amaravati;
      expect(features.isFeatureEnabled('unknown_feature'), isFalse);
      expect(features.isFeatureEnabled(''), isFalse);
    });

    /// Additional test: Verify feature checking is case-insensitive
    test('Feature checking is case-insensitive', () {
      final features = RegionFeatures.amaravati;

      expect(
        features.isFeatureEnabled('DETAILED_PLOT_BOUNDARIES'),
        isTrue,
      );
      expect(
        features.isFeatureEnabled('Detailed_Plot_Boundaries'),
        isTrue,
      );
      expect(
        features.isFeatureEnabled('detailed_plot_boundaries'),
        isTrue,
      );
    });
  });
}
