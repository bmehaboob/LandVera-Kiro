# Design Document

## Overview

LandVera is a cross-platform Flutter application with an AWS backend that provides land record access, GPS navigation to plots, government land rate lookup, and a verified property marketplace. The architecture follows a clean separation between presentation, business logic, and data layers, with Riverpod for state management and offline-first design principles.

## Architecture

```mermaid
graph TB
    subgraph "Flutter App"
        UI[Presentation Layer]
        BL[Business Logic - Riverpod]
        DL[Data Layer]
        
        UI --> BL
        BL --> DL
    end
    
    subgraph "Local Storage"
        Hive[(Hive DB)]
        SQLite[(SQLite)]
        SP[(SharedPreferences)]
    end
    
    subgraph "AWS Backend"
        Cognito[Amazon Cognito]
        AppSync[AWS AppSync GraphQL]
        Lambda[AWS Lambda]
        DynamoDB[(DynamoDB)]
        S3[(S3 Storage)]
        LocationSvc[Amazon Location Service]
        Bedrock[Amazon Bedrock]
        Polly[Amazon Polly]
    end
    
    subgraph "External Services"
        Firebase[Firebase Auth]
        OSM[OpenStreetMap]
        OSRM[OSRM Routing]
        GovAPI[Government APIs]
    end
    
    DL --> Hive
    DL --> SQLite
    DL --> SP
    DL --> AppSync
    DL --> Firebase
    DL --> OSM
    DL --> OSRM
    
    AppSync --> Lambda
    Lambda --> DynamoDB
    Lambda --> S3
    Lambda --> LocationSvc
    Lambda --> Bedrock
    Lambda --> Polly
    Lambda --> GovAPI
```

### Layer Responsibilities

**Presentation Layer**: Flutter widgets, screens, and UI components. Consumes state from Riverpod providers and dispatches user actions.

**Business Logic Layer**: Riverpod providers managing application state, use cases, and business rules. Handles caching strategies and offline/online synchronization.

**Data Layer**: Repository pattern implementation with remote and local data sources. Abstracts API calls, database operations, and external service integrations.

## Components and Interfaces

### 1. Authentication Module

```dart
/// Handles user authentication via Firebase
abstract class IAuthService {
  /// Sign in with Google OAuth
  Future<AuthResult> signInWithGoogle();
  
  /// Sign in with phone OTP
  Future<void> sendOTP(String phoneNumber);
  Future<AuthResult> verifyOTP(String phoneNumber, String otp);
  
  /// Sign out and clear session
  Future<void> signOut();
  
  /// Get current authenticated user
  User? get currentUser;
  
  /// Stream of auth state changes
  Stream<User?> get authStateChanges;
}

class AuthResult {
  final bool success;
  final User? user;
  final String? errorMessage;
}
```

### 2. Plot Finder Module

```dart
/// Manages plot search and map display
abstract class IPlotRepository {
  /// Search plots by various criteria
  Future<List<Plot>> searchPlots(PlotSearchCriteria criteria);
  
  /// Get plot by unique code
  Future<Plot?> getPlotByCode(String plotCode);
  
  /// Get plots within map bounds
  Future<List<Plot>> getPlotsInBounds(LatLngBounds bounds);
  
  /// Get institution markers for map
  Future<List<Institution>> getInstitutions(LatLngBounds bounds);
  
  /// Cache plots locally
  Future<void> cachePlots(List<Plot> plots);
  
  /// Get cached plots
  Future<List<Plot>> getCachedPlots(PlotSearchCriteria criteria);
}

class PlotSearchCriteria {
  final String? plotCode;
  final String? township;
  final String? colony;
  final String? block;
  final String? subCategory;
  final PlotType? plotType;
  final LatLngBounds? bounds;
}
```

### 3. Navigation Module

```dart
/// Provides GPS navigation to plots
abstract class INavigationService {
  /// Calculate route from current location to destination
  Future<Route> calculateRoute(LatLng destination);
  
  /// Start turn-by-turn navigation
  Stream<NavigationUpdate> startNavigation(Route route);
  
  /// Stop active navigation
  void stopNavigation();
  
  /// Get voice instruction in specified language
  Future<Uint8List> getVoiceInstruction(String text, Language language);
  
  /// Open in external maps app
  Future<void> openInExternalMaps(LatLng destination);
}

class NavigationUpdate {
  final LatLng currentLocation;
  final String instruction;
  final double distanceToNextTurn;
  final double totalDistanceRemaining;
  final Duration estimatedTimeRemaining;
  final bool hasArrived;
}

class Route {
  final List<LatLng> polyline;
  final double totalDistance;
  final Duration estimatedDuration;
  final List<RouteStep> steps;
}
```

### 4. Land Rate Module

```dart
/// Fetches official government land rates
abstract class ILandRateRepository {
  /// Get list of districts
  Future<List<District>> getDistricts();
  
  /// Get mandals for a district
  Future<List<Mandal>> getMandals(String districtId);
  
  /// Get villages for a mandal
  Future<List<Village>> getVillages(String mandalId);
  
  /// Get habitation-wise rates
  Future<List<LandRate>> getHabitationRates(String villageId);
  
  /// Get survey number-wise rates
  Future<List<LandRate>> getSurveyRates(String villageId, String surveyNo);
  
  /// Cache rates locally
  Future<void> cacheRates(String villageId, List<LandRate> rates);
  
  /// Get cached rates with timestamp
  Future<CachedRates?> getCachedRates(String villageId);
}

class CachedRates {
  final List<LandRate> rates;
  final DateTime cachedAt;
  final bool isStale;
}
```

### 5. Marketplace Module

```dart
/// Manages property listings and buyer interests
abstract class IMarketplaceRepository {
  /// Get approved listings with filters
  Future<PaginatedResult<Listing>> getListings(ListingFilter filter);
  
  /// Get listing by ID
  Future<Listing?> getListingById(String listingId);
  
  /// Create new listing (pending approval)
  Future<Listing> createListing(CreateListingRequest request);
  
  /// Update own listing
  Future<Listing> updateListing(String listingId, UpdateListingRequest request);
  
  /// Delete own listing
  Future<void> deleteListing(String listingId);
  
  /// Express interest in a listing
  Future<UserInterest> expressInterest(String listingId, String message);
  
  /// Get interests received on own listings
  Future<List<UserInterest>> getReceivedInterests();
  
  /// Respond to an interest
  Future<void> respondToInterest(String interestId, String response);
  
  /// Get user's favorite listings
  Future<List<Listing>> getFavorites();
  
  /// Add/remove favorite
  Future<void> toggleFavorite(String listingId);
}

class ListingFilter {
  final double? minPrice;
  final double? maxPrice;
  final PropertyType? propertyType;
  final String? location;
  final double? minArea;
  final double? maxArea;
  final int page;
  final int pageSize;
}
```

### 6. Admin Module

```dart
/// Admin operations for listing verification
abstract class IAdminRepository {
  /// Get pending listings for review
  Future<List<Listing>> getPendingListings();
  
  /// Approve a listing
  Future<void> approveListing(String listingId);
  
  /// Reject a listing with reason
  Future<void> rejectListing(String listingId, String reason);
  
  /// Flag an approved listing
  Future<void> flagListing(String listingId, String reason);
  
  /// Remove a listing
  Future<void> removeListing(String listingId, String reason);
  
  /// Get admin action logs
  Future<List<AdminAction>> getActionLogs(DateRange range);
}
```

### 7. Cache Manager

```dart
/// Manages offline data and synchronization
abstract class ICacheManager {
  /// Queue an action for later sync
  Future<void> queueAction(SyncAction action);
  
  /// Get pending sync actions
  Future<List<SyncAction>> getPendingActions();
  
  /// Sync all pending actions
  Future<SyncResult> syncPendingActions();
  
  /// Check connectivity status
  Stream<ConnectivityStatus> get connectivityStream;
  
  /// Cache map tiles for offline use
  Future<void> cacheMapTiles(LatLngBounds bounds, int zoomLevel);
  
  /// Clear expired cache
  Future<void> clearExpiredCache();
}

class SyncAction {
  final String id;
  final ActionType type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final int retryCount;
}
```

### 8. Localization Service

```dart
/// Handles multi-language support
abstract class ILocalizationService {
  /// Get current language
  Language get currentLanguage;
  
  /// Set language preference
  Future<void> setLanguage(Language language);
  
  /// Get localized string
  String getString(String key);
  
  /// Translate user-generated content
  Future<String> translateContent(String content, Language targetLanguage);
  
  /// Get voice audio for text
  Future<Uint8List> getVoiceAudio(String text, Language language);
}

enum Language { english, hindi, telugu }
```

## Data Models

### User

```dart
class User {
  final String userId;
  final String email;
  final String displayName;
  final String? phone;
  final String? photoUrl;
  final UserPreferences preferences;
  final SubscriptionStatus subscriptionStatus;
  final DateTime? subscriptionExpiry;
  final UserRole role;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class UserPreferences {
  final Language language;
  final bool pushNotifications;
  final bool emailNotifications;
  final ThemeMode theme;
  final String? defaultRegion;
}

enum SubscriptionStatus { free, premium, expired }
enum UserRole { user, admin }
```

### Plot

```dart
class Plot {
  final String plotCode;
  final String township;
  final String colony;
  final String block;
  final String plotNo;
  final String subCategory;
  final String? ownerName;
  final double area;
  final LatLng location;
  final List<LatLng> geometry; // Polygon coordinates
  final PlotType plotType;
  final Map<String, dynamic> attributes;
  final DateTime lastUpdated;
}

enum PlotType { residential, commercial, mixedUse }
```

### Listing

```dart
class Listing {
  final String listingId;
  final String? plotCode;
  final String title;
  final String description;
  final double price;
  final double area;
  final PropertyType propertyType;
  final LatLng location;
  final String address;
  final List<String> imageUrls;
  final String sellerId;
  final SellerInfo sellerInfo;
  final ListingStatus status;
  final int views;
  final int interests;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final String? rejectionReason;
}

enum PropertyType { plot, house, apartment, commercial, agricultural }
enum ListingStatus { pending, approved, rejected, sold, expired }

class SellerInfo {
  final String name;
  final String? phone;
  final bool isVerified;
}
```

### LandRate

```dart
class LandRate {
  final String district;
  final String mandal;
  final String village;
  final String? surveyNo;
  final String? habitationName;
  final double ratePerSqYard;
  final RateClassification classification;
  final DateTime effectiveDate;
  final String source;
}

enum RateClassification { agriculture, nonAgriculture }
```

### UserInterest

```dart
class UserInterest {
  final String interestId;
  final String userId;
  final String listingId;
  final String message;
  final InterestStatus status;
  final String? sellerResponse;
  final DateTime createdAt;
  final DateTime? respondedAt;
}

enum InterestStatus { pending, viewed, responded }
```

## State Management with Riverpod

```dart
// Auth state
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// Plot search state
final plotSearchProvider = StateNotifierProvider<PlotSearchNotifier, PlotSearchState>((ref) {
  return PlotSearchNotifier(ref.watch(plotRepositoryProvider));
});

// Navigation state
final navigationProvider = StateNotifierProvider<NavigationNotifier, NavigationState>((ref) {
  return NavigationNotifier(ref.watch(navigationServiceProvider));
});

// Marketplace listings
final listingsProvider = FutureProvider.family<PaginatedResult<Listing>, ListingFilter>((ref, filter) {
  return ref.watch(marketplaceRepositoryProvider).getListings(filter);
});

// Offline status
final connectivityProvider = StreamProvider<ConnectivityStatus>((ref) {
  return ref.watch(cacheManagerProvider).connectivityStream;
});
```


## Error Handling

### Error Categories

```dart
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  
  AppException(this.message, {this.code, this.originalError});
}

class AuthException extends AppException {
  AuthException(String message, {String? code}) : super(message, code: code);
}

class NetworkException extends AppException {
  final bool isOffline;
  NetworkException(String message, {this.isOffline = false}) : super(message);
}

class ApiException extends AppException {
  final int? statusCode;
  ApiException(String message, {this.statusCode, String? code}) : super(message, code: code);
}

class ValidationException extends AppException {
  final Map<String, String> fieldErrors;
  ValidationException(String message, this.fieldErrors) : super(message);
}

class CacheException extends AppException {
  CacheException(String message) : super(message);
}
```

### Error Handling Strategy

1. **Network Errors**: Detect offline state, queue actions for sync, show cached data with staleness indicator
2. **API Errors**: Parse error responses, show user-friendly messages, log to Crashlytics
3. **Auth Errors**: Clear invalid sessions, redirect to login, preserve navigation state
4. **Validation Errors**: Highlight invalid fields, show specific error messages
5. **Cache Errors**: Fall back to network, clear corrupted cache, notify user

### Retry Strategy

```dart
class RetryConfig {
  final int maxRetries;
  final Duration initialDelay;
  final double backoffMultiplier;
  
  const RetryConfig({
    this.maxRetries = 3,
    this.initialDelay = const Duration(seconds: 1),
    this.backoffMultiplier = 2.0,
  });
}
```

## Testing Strategy

### Unit Testing

Unit tests verify specific examples and edge cases for individual components:

- **Repository Tests**: Mock API responses, verify data transformation
- **Provider Tests**: Test state transitions, error handling
- **Model Tests**: Serialization/deserialization, validation
- **Service Tests**: Business logic, calculations

### Property-Based Testing

Property-based tests verify universal properties across all inputs using the `fast_check` package for Dart:

- Each property test runs minimum 100 iterations
- Tests are tagged with feature and property references
- Generators create valid domain objects

### Integration Testing

- **API Integration**: Test actual API calls in staging environment
- **Database Integration**: Test Hive/SQLite operations
- **Navigation Integration**: Test OSRM routing integration

### Widget Testing

- **Screen Tests**: Verify UI renders correctly with various states
- **Interaction Tests**: Test user flows and navigation
- **Accessibility Tests**: Verify screen reader compatibility


## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Auth Success Creates Valid User Profile

*For any* valid authentication response (Google or Phone OTP), the Auth_Service shall produce a User object with all required fields (userId, email or phone, displayName) populated.

**Validates: Requirements 1.1, 1.2**

### Property 2: Auth Failure Returns Descriptive Error

*For any* authentication failure scenario, the Auth_Service shall return an AuthResult with success=false and a non-empty errorMessage describing the failure.

**Validates: Requirements 1.4**

### Property 3: Sign Out Clears User Data

*For any* authenticated user, after signing out, the session token shall be null and all cached user-specific data shall be cleared.

**Validates: Requirements 1.5**

### Property 4: Region Selection Enables Appropriate Features

*For any* region selection (Amaravati or Pan-India), the system shall enable exactly the feature set defined for that region—Amaravati enables detailed plot boundaries, Pan-India enables user-submitted listings.

**Validates: Requirements 2.2, 2.3**

### Property 5: Region Preference Round-Trip

*For any* valid region selection, saving the preference and then loading it shall return the same region value.

**Validates: Requirements 2.4**

### Property 6: Region Change Invalidates Cache

*For any* region change, all region-specific cached data (plots, rates, listings) shall be cleared before loading new region data.

**Validates: Requirements 2.5**

### Property 7: Search Results Match Filter Criteria

*For any* plot search with criteria (plotCode, township, colony, block, subCategory, plotType), all returned plots shall match every specified criterion.

**Validates: Requirements 3.5, 3.6, 6.2**

### Property 8: Map Clustering Reduces Rendered Items

*For any* dataset of N plots where N exceeds the clustering threshold, the number of rendered map items shall be less than N.

**Validates: Requirements 3.3**

### Property 9: Route Calculation Produces Valid Routes

*For any* valid origin and destination coordinates, the Navigation_Engine shall produce a Route with non-empty polyline, positive totalDistance, and positive estimatedDuration.

**Validates: Requirements 4.1, 4.6**

### Property 10: Voice Guidance Available for All Languages

*For any* navigation instruction text and any supported language (English, Hindi, Telugu), the Navigation_Engine shall produce non-empty audio data.

**Validates: Requirements 4.3**

### Property 11: GPS Loss Triggers Notification

*For any* active navigation session, when GPS signal is lost, the system shall emit a NavigationUpdate with a signal-lost notification before attempting reacquisition.

**Validates: Requirements 4.7**

### Property 12: Location Hierarchy Consistency

*For any* mandal returned for a district, that mandal's districtId shall match the queried district. *For any* village returned for a mandal, that village's mandalId shall match the queried mandal.

**Validates: Requirements 5.2**

### Property 13: Land Rates Have Valid Classification

*For any* LandRate returned from the Rate_Finder, the classification field shall be either Agriculture or NonAgriculture (never null or invalid).

**Validates: Requirements 5.5**

### Property 14: Cache Round-Trip Preserves Data

*For any* cacheable data (plots, rates, searches, favorites), caching the data and then retrieving it shall produce data equivalent to the original.

**Validates: Requirements 5.7, 10.1, 10.4**

### Property 15: API Fallback Returns Cached Data

*For any* API request that fails due to network unavailability, if cached data exists, the system shall return the cached data with an isStale indicator.

**Validates: Requirements 5.8**

### Property 16: Only Approved Listings Are Publicly Visible

*For any* call to getListings() without admin privileges, all returned listings shall have status equal to "approved".

**Validates: Requirements 6.5**

### Property 17: New Listings Have Pending Status

*For any* newly created listing, the initial status shall be "pending" regardless of the seller's role (unless admin).

**Validates: Requirements 7.4**

### Property 18: Listings Have Required Fields

*For any* valid Listing object, the following fields shall be non-null and valid: listingId, title, price (positive), area (positive), propertyType, location, sellerId.

**Validates: Requirements 6.6, 7.1**

### Property 19: Favorites Round-Trip

*For any* listing added to favorites, querying favorites shall include that listing. *For any* listing removed from favorites, querying favorites shall not include that listing.

**Validates: Requirements 6.3**

### Property 20: Interest Creation Records Required Data

*For any* expressed interest, the created UserInterest shall have non-null interestId, userId, listingId, message, createdAt, and status equal to "pending".

**Validates: Requirements 6.4, 13.1**

### Property 21: Listing Ownership Authorization

*For any* update or delete operation on a listing, the operation shall succeed only if the requesting user's ID matches the listing's sellerId (or user is admin).

**Validates: Requirements 7.6**

### Property 22: View and Inquiry Counters Are Non-Negative

*For any* Listing, the views and interests fields shall be non-negative integers that never decrease (monotonically non-decreasing).

**Validates: Requirements 7.5**

### Property 23: Admin Actions Transition Listing Status

*For any* admin approval action, the listing status shall change from "pending" to "approved". *For any* admin rejection action, the listing status shall change from "pending" to "rejected" with a non-empty rejectionReason.

**Validates: Requirements 8.2, 8.3, 8.4**

### Property 24: Admin Actions Are Logged

*For any* admin action (approve, reject, flag, remove), an AdminAction record shall be created with non-null timestamp, adminId, listingId, and actionType.

**Validates: Requirements 8.5**

### Property 25: Users See Only Their Own Data

*For any* query for user's listings, all returned listings shall have sellerId matching the current user. *For any* query for received inquiries, all returned interests shall be for listings owned by the current user.

**Validates: Requirements 9.2, 9.3, 9.4**

### Property 26: User Preferences Round-Trip

*For any* user preference (language, notifications, theme), saving the preference and then loading it shall return the same value.

**Validates: Requirements 9.6, 9.7**

### Property 27: Offline Actions Are Queued and Synced

*For any* action performed while offline, the action shall be added to the sync queue. When connectivity is restored, all queued actions shall be executed and removed from the queue upon success.

**Validates: Requirements 10.3, 10.5**

### Property 28: All UI Strings Have Translations

*For any* localization key and any supported language (English, Hindi, Telugu), the Localization_Service shall return a non-empty translated string.

**Validates: Requirements 11.1, 11.2**

### Property 29: Interest Response Updates Status and Notifies

*For any* seller response to an interest, the interest status shall change to "responded", the sellerResponse field shall be non-empty, and a notification shall be created for the buyer.

**Validates: Requirements 13.4, 13.5**
