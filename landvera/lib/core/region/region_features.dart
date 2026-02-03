import 'package:equatable/equatable.dart';
import 'region_preference.dart';

/// Features available in each region
class RegionFeatures extends Equatable {
  /// Whether detailed plot boundaries are available
  final bool hasDetailedPlotBoundaries;

  /// Whether user-submitted listings are available
  final bool hasUserSubmittedListings;

  /// Whether government land rates are available
  final bool hasGovernmentRates;

  /// Whether GPS navigation is available
  final bool hasNavigation;

  /// Whether marketplace is available
  final bool hasMarketplace;

  /// Whether admin panel is available
  final bool hasAdminPanel;

  const RegionFeatures({
    required this.hasDetailedPlotBoundaries,
    required this.hasUserSubmittedListings,
    required this.hasGovernmentRates,
    required this.hasNavigation,
    required this.hasMarketplace,
    required this.hasAdminPanel,
  });

  /// Get features for Amaravati region
  /// Amaravati has detailed plot database with boundaries
  static const RegionFeatures amaravati = RegionFeatures(
    hasDetailedPlotBoundaries: true,
    hasUserSubmittedListings: false,
    hasGovernmentRates: true,
    hasNavigation: true,
    hasMarketplace: false,
    hasAdminPanel: false,
  );

  /// Get features for Pan-India region
  /// Pan-India has user-submitted listings mode
  static const RegionFeatures panIndia = RegionFeatures(
    hasDetailedPlotBoundaries: false,
    hasUserSubmittedListings: true,
    hasGovernmentRates: true,
    hasNavigation: true,
    hasMarketplace: true,
    hasAdminPanel: true,
  );

  /// Get features for a specific region
  static RegionFeatures forRegion(RegionPreference region) {
    switch (region) {
      case RegionPreference.amaravati:
        return amaravati;
      case RegionPreference.panIndia:
        return panIndia;
    }
  }

  /// Check if a feature is enabled
  bool isFeatureEnabled(String featureName) {
    switch (featureName.toLowerCase()) {
      case 'detailed_plot_boundaries':
        return hasDetailedPlotBoundaries;
      case 'user_submitted_listings':
        return hasUserSubmittedListings;
      case 'government_rates':
        return hasGovernmentRates;
      case 'navigation':
        return hasNavigation;
      case 'marketplace':
        return hasMarketplace;
      case 'admin_panel':
        return hasAdminPanel;
      default:
        return false;
    }
  }

  @override
  List<Object?> get props => [
        hasDetailedPlotBoundaries,
        hasUserSubmittedListings,
        hasGovernmentRates,
        hasNavigation,
        hasMarketplace,
        hasAdminPanel,
      ];
}
