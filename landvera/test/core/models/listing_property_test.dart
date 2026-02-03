import 'package:glados/glados.dart';
import 'package:landvera/core/models/listing.dart';

/// Custom generators for Listing domain models
extension AnyListing on Any {
  /// Generator for PropertyType enum
  Generator<PropertyType> get propertyTypeGen => choose(PropertyType.values);

  /// Generator for ListingStatus enum
  Generator<ListingStatus> get listingStatusGen => choose(ListingStatus.values);

  /// Generator for non-empty strings (for IDs and titles)
  Generator<String> get nonEmptyString => any.nonEmptyLetterOrDigits;

  /// Generator for valid latitude (-90 to 90)
  Generator<double> get latitudeGen => any.doubleInRange(-90.0, 90.0);

  /// Generator for valid longitude (-180 to 180)
  Generator<double> get longitudeGen => any.doubleInRange(-180.0, 180.0);

  /// Generator for SellerInfo
  Generator<SellerInfo> get sellerInfoGen => any.combine3(
        any.nonEmptyString,
        any.either(any.nonEmptyString, any.null_),
        any.bool,
        (name, phone, isVerified) => SellerInfo(
          name: name,
          phone: phone,
          isVerified: isVerified,
        ),
      );

  /// Generator for valid Listing model
  Generator<Listing> get listingGen => any.combine10(
        any.nonEmptyString, // listingId
        any.nonEmptyString, // title
        any.nonEmptyString, // description
        any.positiveDouble, // price (using glados built-in)
        any.positiveDouble, // area (using glados built-in)
        any.propertyTypeGen, // propertyType
        any.latitudeGen, // latitude
        any.longitudeGen, // longitude
        any.nonEmptyString, // sellerId
        any.sellerInfoGen, // sellerInfo
        (listingId, title, description, price, area, propertyType, latitude,
            longitude, sellerId, sellerInfo) {
          return Listing(
            listingId: listingId,
            title: title,
            description: description,
            price: price,
            area: area,
            propertyType: propertyType,
            latitude: latitude,
            longitude: longitude,
            address: 'Test Address',
            imageUrls: const [],
            sellerId: sellerId,
            sellerInfo: sellerInfo,
            status: ListingStatus.pending,
            createdAt: DateTime.now(),
          );
        },
      );
}

void main() {
  group('Property 18: Listings Have Required Fields', () {
    // Feature: landvera-platform, Property 18: Listings Have Required Fields
    // Validates: Requirements 6.6, 7.1
    //
    // For any valid Listing object, the following fields shall be non-null
    // and valid: listingId, title, price (positive), area (positive),
    // propertyType, location, sellerId.

    Glados(any.listingGen).test(
      'listingId is non-null and non-empty for any valid Listing',
      (listing) {
        expect(listing.listingId, isNotNull);
        expect(listing.listingId, isNotEmpty);
      },
    );

    Glados(any.listingGen).test(
      'title is non-null and non-empty for any valid Listing',
      (listing) {
        expect(listing.title, isNotNull);
        expect(listing.title, isNotEmpty);
      },
    );

    Glados(any.listingGen).test(
      'price is positive for any valid Listing',
      (listing) {
        expect(listing.price, isNotNull);
        expect(listing.price, greaterThan(0));
      },
    );

    Glados(any.listingGen).test(
      'area is positive for any valid Listing',
      (listing) {
        expect(listing.area, isNotNull);
        expect(listing.area, greaterThan(0));
      },
    );

    Glados(any.listingGen).test(
      'propertyType is non-null and valid for any valid Listing',
      (listing) {
        expect(listing.propertyType, isNotNull);
        expect(PropertyType.values, contains(listing.propertyType));
      },
    );

    Glados(any.listingGen).test(
      'location (latitude/longitude) is valid for any valid Listing',
      (listing) {
        // Latitude must be between -90 and 90
        expect(listing.latitude, greaterThanOrEqualTo(-90.0));
        expect(listing.latitude, lessThanOrEqualTo(90.0));
        // Longitude must be between -180 and 180
        expect(listing.longitude, greaterThanOrEqualTo(-180.0));
        expect(listing.longitude, lessThanOrEqualTo(180.0));
      },
    );

    Glados(any.listingGen).test(
      'sellerId is non-null and non-empty for any valid Listing',
      (listing) {
        expect(listing.sellerId, isNotNull);
        expect(listing.sellerId, isNotEmpty);
      },
    );

    Glados(any.listingGen).test(
      'all required fields are present and valid for any valid Listing',
      (listing) {
        // Combined property test verifying all required fields at once
        expect(listing.listingId, isNotNull);
        expect(listing.listingId, isNotEmpty);
        expect(listing.title, isNotNull);
        expect(listing.title, isNotEmpty);
        expect(listing.price, greaterThan(0));
        expect(listing.area, greaterThan(0));
        expect(listing.propertyType, isNotNull);
        expect(PropertyType.values, contains(listing.propertyType));
        expect(listing.latitude, greaterThanOrEqualTo(-90.0));
        expect(listing.latitude, lessThanOrEqualTo(90.0));
        expect(listing.longitude, greaterThanOrEqualTo(-180.0));
        expect(listing.longitude, lessThanOrEqualTo(180.0));
        expect(listing.sellerId, isNotNull);
        expect(listing.sellerId, isNotEmpty);
      },
    );
  });
}
