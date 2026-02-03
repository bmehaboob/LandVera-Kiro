import 'package:glados/glados.dart';
import 'package:landvera/core/models/land_rate.dart';

/// Custom generators for LandRate domain models
extension AnyLandRate on Any {
  /// Generator for RateClassification enum
  Generator<RateClassification> get rateClassificationGen =>
      choose(RateClassification.values);

  /// Generator for non-empty strings (for location names)
  Generator<String> get nonEmptyString => any.nonEmptyLetterOrDigits;

  /// Generator for positive rate values
  Generator<double> get positiveRateGen => any.positiveDouble;

  /// Generator for DateTime
  Generator<DateTime> get dateTimeGen => any.combine3(
        any.intInRange(2000, 2030),
        any.intInRange(1, 12),
        any.intInRange(1, 28),
        (year, month, day) => DateTime(year, month, day),
      );

  /// Generator for valid LandRate model
  Generator<LandRate> get landRateGen => any.combine9(
        any.nonEmptyString, // district
        any.nonEmptyString, // mandal
        any.nonEmptyString, // village
        any.either(any.nonEmptyString, any.null_), // surveyNo (optional)
        any.either(any.nonEmptyString, any.null_), // habitationName (optional)
        any.positiveRateGen, // ratePerSqYard
        any.rateClassificationGen, // classification
        any.dateTimeGen, // effectiveDate
        any.nonEmptyString, // source
        (district, mandal, village, surveyNo, habitationName, ratePerSqYard,
            classification, effectiveDate, source) {
          return LandRate(
            district: district,
            mandal: mandal,
            village: village,
            surveyNo: surveyNo,
            habitationName: habitationName,
            ratePerSqYard: ratePerSqYard,
            classification: classification,
            effectiveDate: effectiveDate,
            source: source,
          );
        },
      );
}

void main() {
  group('Property 13: Land Rates Have Valid Classification', () {
    // Feature: landvera-platform, Property 13: Land Rates Have Valid Classification
    // Validates: Requirements 5.5
    //
    // For any LandRate returned from the Rate_Finder, the classification
    // field shall be either Agriculture or NonAgriculture (never null or invalid).

    Glados(any.landRateGen).test(
      'classification is always a valid RateClassification value',
      (landRate) {
        expect(landRate.classification, isNotNull);
        expect(
          RateClassification.values,
          contains(landRate.classification),
        );
      },
    );

    Glados(any.landRateGen).test(
      'classification is either agriculture or nonAgriculture',
      (landRate) {
        expect(
          landRate.classification == RateClassification.agriculture ||
              landRate.classification == RateClassification.nonAgriculture,
          isTrue,
          reason:
              'Classification must be either agriculture or nonAgriculture',
        );
      },
    );

    Glados(any.landRateGen).test(
      'classification survives JSON round-trip with valid value',
      (landRate) {
        final json = landRate.toJson();
        final restored = LandRate.fromJson(json);

        expect(restored.classification, isNotNull);
        expect(
          RateClassification.values,
          contains(restored.classification),
        );
        expect(restored.classification, equals(landRate.classification));
      },
    );
  });
}
