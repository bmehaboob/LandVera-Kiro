# Implementation Plan: LandVera Platform

## Overview

This implementation plan breaks down the LandVera platform into incremental coding tasks. Each task builds on previous work, starting with core infrastructure and progressing through feature modules. Property-based tests validate correctness properties from the design document.

## Tasks

- [x] 1. Project Setup and Core Infrastructure
  - [x] 1.1 Initialize Flutter project with folder structure
    - Create lib/core, lib/features, lib/shared directories
    - Configure pubspec.yaml with dependencies (riverpod, hive, flutter_map, geolocator)
    - Set up analysis_options.yaml with lint rules
    - _Requirements: Project structure_

  - [x] 1.2 Set up Riverpod dependency injection
    - Create ProviderScope wrapper in main.dart
    - Create core providers file for shared dependencies
    - _Requirements: State management foundation_

  - [x] 1.3 Configure Hive for local storage
    - Initialize Hive in main.dart
    - Create type adapters for core models
    - _Requirements: 10.1_

  - [x] 1.4 Write property test for cache round-trip

    - **Property 14: Cache Round-Trip Preserves Data**
    - **Validates: Requirements 5.7, 10.1, 10.4**

- [x] 2. Data Models and Serialization
  - [x] 2.1 Implement User model
    - Create User, UserPreferences, SubscriptionStatus, UserRole classes
    - Implement JSON serialization/deserialization
    - Implement Hive type adapter
    - _Requirements: 9.1_

  - [x] 2.2 Implement Plot model
    - Create Plot, PlotType, PlotSearchCriteria classes
    - Implement JSON serialization with geometry (polygon) support
    - Implement Hive type adapter
    - _Requirements: 3.1, 3.5_

  - [x] 2.3 Implement Listing model
    - Create Listing, PropertyType, ListingStatus, SellerInfo classes
    - Implement JSON serialization
    - Implement Hive type adapter
    - _Requirements: 6.6, 7.1_

  - [x] 2.4 Write property test for listing required fields

    - **Property 18: Listings Have Required Fields**
    - **Validates: Requirements 6.6, 7.1**

  - [x] 2.5 Implement LandRate model
    - Create LandRate, RateClassification, District, Mandal, Village classes
    - Implement JSON serialization
    - _Requirements: 5.1, 5.5_

  - [x] 2.6 Write property test for land rate classification

    - **Property 13: Land Rates Have Valid Classification**
    - **Validates: Requirements 5.5**

  - [x] 2.7 Implement UserInterest model
    - Create UserInterest, InterestStatus classes
    - Implement JSON serialization
    - _Requirements: 13.1_

  - [x] 2.8 Write property test for interest creation

    - **Property 20: Interest Creation Records Required Data**
    - **Validates: Requirements 6.4, 13.1**

- [x] 3. Checkpoint - Core Models Complete
  - Ensure all tests pass, ask the user if questions arise.

- [x] 4. Authentication Module
  - [x] 4.1 Create IAuthService interface
    - Define abstract class with all auth methods
    - Create AuthResult, AuthException classes
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

  - [x] 4.2 Implement FirebaseAuthService
    - Implement Google Sign-in flow
    - Implement Phone OTP send and verify
    - Implement sign out with session clearing
    - _Requirements: 1.1, 1.2, 1.5_

  - [x] 4.3 Write property test for auth success

    - **Property 1: Auth Success Creates Valid User Profile**
    - **Validates: Requirements 1.1, 1.2**

  - [x] 4.4 Write property test for auth failure

    - **Property 2: Auth Failure Returns Descriptive Error**
    - **Validates: Requirements 1.4**

  - [x] 4.5 Write property test for sign out

    - **Property 3: Sign Out Clears User Data**
    - **Validates: Requirements 1.5**

  - [x] 4.6 Create auth state provider
    - Implement authStateProvider with StreamProvider
    - Handle auth state changes
    - _Requirements: 1.3_

  - [x] 4.7 Configure Firebase App Check
    - Enable App Check for API security
    - Configure attestation providers
    - _Requirements: 1.6_

- [-] 5. Region Selection Module
  - [x] 5.1 Implement region preference storage
    - Create RegionPreference enum and storage
    - Implement save/load with SharedPreferences
    - _Requirements: 2.1, 2.4_

  - [ ]* 5.2 Write property test for region preference round-trip
    - **Property 5: Region Preference Round-Trip**
    - **Validates: Requirements 2.4**

  - [x] 5.3 Implement region feature flags
    - Create RegionFeatures class with feature availability
    - Implement feature enablement based on region
    - _Requirements: 2.2, 2.3_

  - [ ]* 5.4 Write property test for region features
    - **Property 4: Region Selection Enables Appropriate Features**
    - **Validates: Requirements 2.2, 2.3**

  - [x] 5.5 Implement cache invalidation on region change
    - Clear region-specific caches when region changes
    - _Requirements: 2.5_

  - [x]* 5.6 Write property test for cache invalidation
    - **Property 6: Region Change Invalidates Cache**
    - **Validates: Requirements 2.5**

- [ ] 6. Checkpoint - Auth and Region Complete
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 7. Cache Manager Module
  - [ ] 7.1 Create ICacheManager interface
    - Define abstract class with cache and sync methods
    - Create SyncAction, SyncResult classes
    - _Requirements: 10.1, 10.3, 10.5_

  - [ ] 7.2 Implement HiveCacheManager
    - Implement plot caching with Hive
    - Implement rate caching
    - Implement favorites and search history caching
    - _Requirements: 10.1, 10.4_

  - [ ] 7.3 Implement offline action queue
    - Queue actions when offline
    - Implement sync on connectivity restore
    - _Requirements: 10.3, 10.5_

  - [ ]* 7.4 Write property test for offline queue sync
    - **Property 27: Offline Actions Are Queued and Synced**
    - **Validates: Requirements 10.3, 10.5**

  - [ ] 7.5 Implement connectivity monitoring
    - Create connectivity stream provider
    - Detect online/offline state changes
    - Display offline mode indicator to user
    - _Requirements: 10.6_

  - [ ] 7.6 Implement map tile caching
    - Cache map tiles for offline viewing
    - Manage tile cache size and expiry
    - _Requirements: 10.2_

- [ ] 8. Plot Finder Module
  - [ ] 8.1 Create IPlotRepository interface
    - Define abstract class with search and cache methods
    - _Requirements: 3.5, 3.6_

  - [ ] 8.2 Implement PlotRepository
    - Implement searchPlots with criteria filtering
    - Implement getPlotByCode
    - Implement getPlotsInBounds for map display
    - _Requirements: 3.5, 3.6, 3.7_

  - [ ]* 8.3 Write property test for search results
    - **Property 7: Search Results Match Filter Criteria**
    - **Validates: Requirements 3.5, 3.6, 6.2**

  - [ ] 8.4 Implement map clustering logic
    - Create clustering algorithm for large datasets
    - Reduce rendered items when threshold exceeded
    - _Requirements: 3.3_

  - [ ]* 8.5 Write property test for clustering
    - **Property 8: Map Clustering Reduces Rendered Items**
    - **Validates: Requirements 3.3**

  - [ ] 8.6 Create plot search state provider
    - Implement PlotSearchNotifier with Riverpod
    - Handle search state and results
    - _Requirements: 3.5_

- [ ] 9. Checkpoint - Plot Finder Complete
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 10. Navigation Module
  - [ ] 10.1 Create INavigationService interface
    - Define abstract class with route and navigation methods
    - Create Route, RouteStep, NavigationUpdate classes
    - _Requirements: 4.1, 4.6_

  - [ ] 10.2 Implement OSRMNavigationService
    - Integrate with OSRM API for route calculation
    - Parse route response into Route object
    - _Requirements: 4.1, 4.2, 4.6_

  - [ ]* 10.3 Write property test for route calculation
    - **Property 9: Route Calculation Produces Valid Routes**
    - **Validates: Requirements 4.1, 4.6**

  - [ ] 10.4 Implement turn-by-turn navigation stream
    - Create navigation update stream
    - Track current location against route
    - Generate turn instructions
    - _Requirements: 4.4_

  - [ ] 10.5 Implement GPS signal handling
    - Detect GPS signal loss
    - Emit notification and attempt reacquisition
    - _Requirements: 4.7_

  - [ ]* 10.6 Write property test for GPS loss handling
    - **Property 11: GPS Loss Triggers Notification**
    - **Validates: Requirements 4.7**

  - [ ] 10.7 Implement voice guidance with Amazon Polly
    - Integrate Polly for TTS
    - Support English, Hindi, Telugu
    - _Requirements: 4.3, 11.3_

  - [ ]* 10.8 Write property test for voice guidance languages
    - **Property 10: Voice Guidance Available for All Languages**
    - **Validates: Requirements 4.3**

  - [ ] 10.9 Implement external maps integration
    - Open Google Maps with destination coordinates
    - _Requirements: 4.5_

- [ ] 11. Land Rate Module
  - [ ] 11.1 Create ILandRateRepository interface
    - Define abstract class with rate fetching methods
    - Create CachedRates class
    - _Requirements: 5.1, 5.2_

  - [ ] 11.2 Implement LandRateRepository
    - Integrate with government APIs
    - Implement cascading selection (District → Mandal → Village)
    - Implement habitation-wise and survey-wise modes
    - _Requirements: 5.1, 5.2, 5.3, 5.4_

  - [ ]* 11.3 Write property test for location hierarchy
    - **Property 12: Location Hierarchy Consistency**
    - **Validates: Requirements 5.2**

  - [ ] 11.4 Implement rate caching with fallback
    - Cache rates locally
    - Return cached data when API unavailable
    - Include staleness indicator
    - _Requirements: 5.7, 5.8_

  - [ ]* 11.5 Write property test for API fallback
    - **Property 15: API Fallback Returns Cached Data**
    - **Validates: Requirements 5.8**

- [ ] 12. Checkpoint - Navigation and Rates Complete
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 13. Marketplace Module - Browsing
  - [ ] 13.1 Create IMarketplaceRepository interface
    - Define abstract class with listing and interest methods
    - Create ListingFilter, PaginatedResult classes
    - _Requirements: 6.1, 6.2_

  - [ ] 13.2 Implement MarketplaceRepository - listing queries
    - Implement getListings with filters
    - Ensure only approved listings returned
    - Implement getListingById
    - _Requirements: 6.1, 6.2, 6.5_

  - [ ]* 13.3 Write property test for approved listings only
    - **Property 16: Only Approved Listings Are Publicly Visible**
    - **Validates: Requirements 6.5**

  - [ ] 13.4 Implement favorites functionality
    - Add/remove favorites
    - Get user's favorites list
    - _Requirements: 6.3_

  - [ ]* 13.5 Write property test for favorites round-trip
    - **Property 19: Favorites Round-Trip**
    - **Validates: Requirements 6.3**

  - [ ] 13.6 Implement express interest
    - Create UserInterest record
    - Trigger notification to seller
    - _Requirements: 6.4, 13.1, 13.2_

- [ ] 14. Marketplace Module - Selling
  - [ ] 14.1 Implement listing creation
    - Create listing with pending status
    - Validate required fields
    - _Requirements: 7.1, 7.4_

  - [ ]* 14.2 Write property test for new listing status
    - **Property 17: New Listings Have Pending Status**
    - **Validates: Requirements 7.4**

  - [ ] 14.3 Implement listing update and delete
    - Verify ownership before modification
    - Update listing fields
    - Delete listing
    - _Requirements: 7.6_

  - [ ]* 14.4 Write property test for ownership authorization
    - **Property 21: Listing Ownership Authorization**
    - **Validates: Requirements 7.6**

  - [ ] 14.5 Implement view and inquiry tracking
    - Increment view count on listing view
    - Track inquiry count
    - _Requirements: 7.5_

  - [ ]* 14.6 Write property test for counter invariants
    - **Property 22: View and Inquiry Counters Are Non-Negative**
    - **Validates: Requirements 7.5**

  - [ ] 14.7 Implement interest response
    - Allow seller to respond to interest
    - Update interest status
    - Notify buyer
    - _Requirements: 13.4, 13.5_

  - [ ]* 14.8 Write property test for interest response
    - **Property 29: Interest Response Updates Status and Notifies**
    - **Validates: Requirements 13.4, 13.5**

  - [ ] 14.9 Implement listing expiry and renewal
    - Check listing expiry dates
    - Notify seller when listing expires
    - Provide renewal options
    - _Requirements: 7.7_

- [ ] 15. Checkpoint - Marketplace Complete
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 16. Admin Module
  - [ ] 16.1 Create IAdminRepository interface
    - Define abstract class with admin methods
    - Create AdminAction class
    - _Requirements: 8.1, 8.5_

  - [ ] 16.2 Implement AdminRepository
    - Get pending listings
    - Approve/reject listings
    - Flag/remove listings
    - _Requirements: 8.1, 8.2, 8.3, 8.4_

  - [ ]* 16.3 Write property test for admin status transitions
    - **Property 23: Admin Actions Transition Listing Status**
    - **Validates: Requirements 8.2, 8.3, 8.4**

  - [ ] 16.4 Implement admin action logging
    - Log all admin actions with timestamp and admin ID
    - _Requirements: 8.5_

  - [ ]* 16.5 Write property test for admin logging
    - **Property 24: Admin Actions Are Logged**
    - **Validates: Requirements 8.5**

- [ ] 17. User Profile Module
  - [ ] 17.1 Implement user data queries
    - Get user's listings
    - Get user's received inquiries
    - Get user's search history
    - _Requirements: 9.2, 9.3, 9.4_

  - [ ]* 17.2 Write property test for user data isolation
    - **Property 25: Users See Only Their Own Data**
    - **Validates: Requirements 9.2, 9.3, 9.4**

  - [ ] 17.3 Implement user preferences
    - Save/load language preference
    - Save/load notification preferences
    - _Requirements: 9.6, 9.7_

  - [ ]* 17.4 Write property test for preferences round-trip
    - **Property 26: User Preferences Round-Trip**
    - **Validates: Requirements 9.6, 9.7**

- [ ] 18. Localization Module
  - [ ] 18.1 Create ILocalizationService interface
    - Define abstract class with localization methods
    - Create Language enum
    - _Requirements: 11.1_

  - [ ] 18.2 Implement LocalizationService
    - Load localization files for English, Hindi, Telugu
    - Implement getString with fallback
    - _Requirements: 11.1, 11.2_

  - [ ]* 18.3 Write property test for translation coverage
    - **Property 28: All UI Strings Have Translations**
    - **Validates: Requirements 11.1, 11.2**

  - [ ] 18.4 Implement content translation
    - Integrate translation service for user-generated content
    - _Requirements: 11.4_

  - [ ] 18.5 Implement immediate language switching
    - Update all UI text immediately on language change
    - Rebuild widget tree with new locale
    - _Requirements: 11.5_

- [ ] 19. Checkpoint - All Modules Complete
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 20. UI Implementation - Core Screens
  - [ ] 20.1 Implement app shell and navigation
    - Create bottom navigation with Home, Map, Marketplace, Profile tabs
    - Implement navigation routing
    - _Requirements: UI foundation_

  - [ ] 20.2 Implement auth screens
    - Create login screen with Google and Phone options
    - Create OTP verification screen
    - _Requirements: 1.1, 1.2_

  - [ ] 20.3 Implement region selection screen
    - Create first-launch region picker
    - _Requirements: 2.1_

  - [ ] 20.4 Implement home screen
    - Create dashboard with quick actions
    - Show recent searches and favorites
    - _Requirements: 9.2_

- [ ] 21. UI Implementation - Map and Navigation
  - [ ] 21.1 Implement interactive map screen
    - Integrate flutter_map with OpenStreetMap
    - Display plot polygons and markers
    - Implement layer switching
    - _Requirements: 3.1, 3.2, 3.4_

  - [ ] 21.2 Implement plot search UI
    - Create search bar with filters
    - Display search results
    - _Requirements: 3.5, 3.6_

  - [ ] 21.3 Implement plot detail sheet
    - Show plot details on selection
    - Add navigate button
    - _Requirements: 3.7_

  - [ ] 21.4 Implement navigation screen
    - Show route on map
    - Display turn-by-turn instructions
    - Play voice guidance
    - _Requirements: 4.1, 4.3, 4.4_

- [ ] 22. UI Implementation - Land Rates
  - [ ] 22.1 Implement land rate finder screen
    - Create cascading dropdowns for location selection
    - Toggle between habitation and survey modes
    - _Requirements: 5.2, 5.3, 5.4_

  - [ ] 22.2 Implement rate results table
    - Display rate data in table format
    - Show staleness indicator for cached data
    - _Requirements: 5.6, 5.8_

- [ ] 23. UI Implementation - Marketplace
  - [ ] 23.1 Implement listings browse screen
    - Create list/grid view toggle
    - Implement filter panel
    - _Requirements: 6.1, 6.2_

  - [ ] 23.2 Implement listing detail screen
    - Show photos, details, map location
    - Add favorite and express interest buttons
    - _Requirements: 6.3, 6.4, 6.6_

  - [ ] 23.3 Implement create listing screen
    - Create form for listing details
    - Implement photo upload
    - Implement map location picker
    - _Requirements: 7.1, 7.2, 7.3_

  - [ ] 23.4 Implement seller dashboard
    - Show user's listings with status
    - Display received inquiries
    - _Requirements: 7.5, 9.3, 9.4_

- [ ] 24. UI Implementation - Profile and Settings
  - [ ] 24.1 Implement profile screen
    - Display user info
    - Show subscription status
    - _Requirements: 9.1, 9.5_

  - [ ] 24.2 Implement settings screen
    - Language selection
    - Notification preferences
    - Region change option
    - _Requirements: 9.6, 9.7, 2.4_

- [ ] 25. Final Checkpoint - All Features Complete
  - Ensure all tests pass, ask the user if questions arise.
  - Verify all requirements are implemented
  - Run full test suite

- [ ] 26. Performance Optimization
  - [ ] 26.1 Optimize app startup time
    - Profile cold start performance
    - Implement lazy loading for non-critical modules
    - Target < 3 seconds cold start
    - _Requirements: 12.1_

  - [ ] 26.2 Optimize map loading
    - Implement progressive tile loading
    - Cache frequently accessed tiles
    - Target < 2 seconds map load
    - _Requirements: 12.2_

  - [ ] 26.3 Optimize search performance
    - Implement search result pagination
    - Add search debouncing
    - Target < 1 second search results
    - _Requirements: 12.3_

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- Property tests validate universal correctness properties
- Unit tests validate specific examples and edge cases
- Use `fast_check` package for property-based testing in Dart
