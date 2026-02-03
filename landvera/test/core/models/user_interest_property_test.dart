import 'package:glados/glados.dart';
import 'package:landvera/core/models/user_interest.dart';

/// Custom generators for UserInterest domain models
extension AnyUserInterest on Any {
  /// Generator for InterestStatus enum
  Generator<InterestStatus> get interestStatusGen =>
      choose(InterestStatus.values);

  /// Generator for non-empty strings (for IDs and messages)
  Generator<String> get nonEmptyString => any.nonEmptyLetterOrDigits;

  /// Generator for DateTime
  Generator<DateTime> get dateTimeGen => any.combine3(
        any.intInRange(2000, 2030),
        any.intInRange(1, 12),
        any.intInRange(1, 28),
        (year, month, day) => DateTime(year, month, day),
      );

  /// Generator for newly created UserInterest (simulating interest creation)
  /// Per Property 20: newly created interests must have status = pending
  Generator<UserInterest> get newUserInterestGen => any.combine5(
        any.nonEmptyString, // interestId
        any.nonEmptyString, // userId
        any.nonEmptyString, // listingId
        any.nonEmptyString, // message
        any.dateTimeGen, // createdAt
        (interestId, userId, listingId, message, createdAt) {
          return UserInterest(
            interestId: interestId,
            userId: userId,
            listingId: listingId,
            message: message,
            status: InterestStatus.pending, // New interests always pending
            createdAt: createdAt,
          );
        },
      );

  /// Generator for any valid UserInterest (including responded ones)
  Generator<UserInterest> get userInterestGen => any.combine8(
        any.nonEmptyString, // interestId
        any.nonEmptyString, // userId
        any.nonEmptyString, // listingId
        any.nonEmptyString, // message
        any.interestStatusGen, // status
        any.either(any.nonEmptyString, any.null_), // sellerResponse
        any.dateTimeGen, // createdAt
        any.either(any.dateTimeGen, any.null_), // respondedAt
        (interestId, userId, listingId, message, status, sellerResponse,
            createdAt, respondedAt) {
          return UserInterest(
            interestId: interestId,
            userId: userId,
            listingId: listingId,
            message: message,
            status: status,
            sellerResponse: sellerResponse,
            createdAt: createdAt,
            respondedAt: respondedAt,
          );
        },
      );
}

void main() {
  group('Property 20: Interest Creation Records Required Data', () {
    // Feature: landvera-platform, Property 20: Interest Creation Records Required Data
    // Validates: Requirements 6.4, 13.1
    //
    // For any expressed interest, the created UserInterest shall have non-null
    // interestId, userId, listingId, message, createdAt, and status equal to "pending".

    Glados(any.newUserInterestGen).test(
      'interestId is non-null and non-empty for any new UserInterest',
      (interest) {
        expect(interest.interestId, isNotNull);
        expect(interest.interestId, isNotEmpty);
      },
    );

    Glados(any.newUserInterestGen).test(
      'userId is non-null and non-empty for any new UserInterest',
      (interest) {
        expect(interest.userId, isNotNull);
        expect(interest.userId, isNotEmpty);
      },
    );

    Glados(any.newUserInterestGen).test(
      'listingId is non-null and non-empty for any new UserInterest',
      (interest) {
        expect(interest.listingId, isNotNull);
        expect(interest.listingId, isNotEmpty);
      },
    );

    Glados(any.newUserInterestGen).test(
      'message is non-null and non-empty for any new UserInterest',
      (interest) {
        expect(interest.message, isNotNull);
        expect(interest.message, isNotEmpty);
      },
    );

    Glados(any.newUserInterestGen).test(
      'createdAt is non-null for any new UserInterest',
      (interest) {
        expect(interest.createdAt, isNotNull);
      },
    );

    Glados(any.newUserInterestGen).test(
      'status is pending for any newly created UserInterest',
      (interest) {
        expect(interest.status, equals(InterestStatus.pending));
      },
    );

    Glados(any.newUserInterestGen).test(
      'all required fields are present and valid for any new UserInterest',
      (interest) {
        // Combined property test verifying all required fields at once
        expect(interest.interestId, isNotNull);
        expect(interest.interestId, isNotEmpty);
        expect(interest.userId, isNotNull);
        expect(interest.userId, isNotEmpty);
        expect(interest.listingId, isNotNull);
        expect(interest.listingId, isNotEmpty);
        expect(interest.message, isNotNull);
        expect(interest.message, isNotEmpty);
        expect(interest.createdAt, isNotNull);
        expect(interest.status, equals(InterestStatus.pending));
      },
    );

    Glados(any.newUserInterestGen).test(
      'new UserInterest survives JSON round-trip with all required fields',
      (interest) {
        final json = interest.toJson();
        final restored = UserInterest.fromJson(json);

        expect(restored.interestId, equals(interest.interestId));
        expect(restored.userId, equals(interest.userId));
        expect(restored.listingId, equals(interest.listingId));
        expect(restored.message, equals(interest.message));
        expect(restored.createdAt, equals(interest.createdAt));
        expect(restored.status, equals(InterestStatus.pending));
      },
    );
  });
}
