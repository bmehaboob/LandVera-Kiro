import 'package:equatable/equatable.dart';

/// Rate classification for land
enum RateClassification {
  agriculture,
  nonAgriculture,
}

/// District model
class District extends Equatable {
  final String districtId;
  final String name;
  final String? code;

  const District({
    required this.districtId,
    required this.name,
    this.code,
  });

  District copyWith({
    String? districtId,
    String? name,
    String? code,
  }) =>
      District(
        districtId: districtId ?? this.districtId,
        name: name ?? this.name,
        code: code ?? this.code,
      );

  Map<String, dynamic> toJson() => {
        'districtId': districtId,
        'name': name,
        'code': code,
      };

  factory District.fromJson(Map<String, dynamic> json) => District(
        districtId: json['districtId'] as String,
        name: json['name'] as String,
        code: json['code'] as String?,
      );

  @override
  List<Object?> get props => [districtId, name, code];
}

/// Mandal model
class Mandal extends Equatable {
  final String mandalId;
  final String districtId;
  final String name;
  final String? code;

  const Mandal({
    required this.mandalId,
    required this.districtId,
    required this.name,
    this.code,
  });

  Mandal copyWith({
    String? mandalId,
    String? districtId,
    String? name,
    String? code,
  }) =>
      Mandal(
        mandalId: mandalId ?? this.mandalId,
        districtId: districtId ?? this.districtId,
        name: name ?? this.name,
        code: code ?? this.code,
      );

  Map<String, dynamic> toJson() => {
        'mandalId': mandalId,
        'districtId': districtId,
        'name': name,
        'code': code,
      };

  factory Mandal.fromJson(Map<String, dynamic> json) => Mandal(
        mandalId: json['mandalId'] as String,
        districtId: json['districtId'] as String,
        name: json['name'] as String,
        code: json['code'] as String?,
      );

  @override
  List<Object?> get props => [mandalId, districtId, name, code];
}

/// Village model
class Village extends Equatable {
  final String villageId;
  final String mandalId;
  final String name;
  final String? code;

  const Village({
    required this.villageId,
    required this.mandalId,
    required this.name,
    this.code,
  });

  Village copyWith({
    String? villageId,
    String? mandalId,
    String? name,
    String? code,
  }) =>
      Village(
        villageId: villageId ?? this.villageId,
        mandalId: mandalId ?? this.mandalId,
        name: name ?? this.name,
        code: code ?? this.code,
      );

  Map<String, dynamic> toJson() => {
        'villageId': villageId,
        'mandalId': mandalId,
        'name': name,
        'code': code,
      };

  factory Village.fromJson(Map<String, dynamic> json) => Village(
        villageId: json['villageId'] as String,
        mandalId: json['mandalId'] as String,
        name: json['name'] as String,
        code: json['code'] as String?,
      );

  @override
  List<Object?> get props => [villageId, mandalId, name, code];
}

/// Land rate model
class LandRate extends Equatable {
  final String district;
  final String mandal;
  final String village;
  final String? surveyNo;
  final String? habitationName;
  final double ratePerSqYard;
  final RateClassification classification;
  final DateTime effectiveDate;
  final String source;

  const LandRate({
    required this.district,
    required this.mandal,
    required this.village,
    this.surveyNo,
    this.habitationName,
    required this.ratePerSqYard,
    required this.classification,
    required this.effectiveDate,
    required this.source,
  });

  LandRate copyWith({
    String? district,
    String? mandal,
    String? village,
    String? surveyNo,
    String? habitationName,
    double? ratePerSqYard,
    RateClassification? classification,
    DateTime? effectiveDate,
    String? source,
  }) =>
      LandRate(
        district: district ?? this.district,
        mandal: mandal ?? this.mandal,
        village: village ?? this.village,
        surveyNo: surveyNo ?? this.surveyNo,
        habitationName: habitationName ?? this.habitationName,
        ratePerSqYard: ratePerSqYard ?? this.ratePerSqYard,
        classification: classification ?? this.classification,
        effectiveDate: effectiveDate ?? this.effectiveDate,
        source: source ?? this.source,
      );

  Map<String, dynamic> toJson() => {
        'district': district,
        'mandal': mandal,
        'village': village,
        'surveyNo': surveyNo,
        'habitationName': habitationName,
        'ratePerSqYard': ratePerSqYard,
        'classification': classification.name,
        'effectiveDate': effectiveDate.toIso8601String(),
        'source': source,
      };

  factory LandRate.fromJson(Map<String, dynamic> json) => LandRate(
        district: json['district'] as String,
        mandal: json['mandal'] as String,
        village: json['village'] as String,
        surveyNo: json['surveyNo'] as String?,
        habitationName: json['habitationName'] as String?,
        ratePerSqYard: (json['ratePerSqYard'] as num).toDouble(),
        classification: RateClassification.values.firstWhere(
          (e) => e.name == json['classification'],
          orElse: () => RateClassification.agriculture,
        ),
        effectiveDate: DateTime.parse(json['effectiveDate'] as String),
        source: json['source'] as String,
      );

  @override
  List<Object?> get props => [
        district,
        mandal,
        village,
        surveyNo,
        habitationName,
        ratePerSqYard,
        classification,
        effectiveDate,
        source,
      ];
}

/// Cached rates with timestamp
class CachedRates extends Equatable {
  final List<LandRate> rates;
  final DateTime cachedAt;
  final bool isStale;

  const CachedRates({
    required this.rates,
    required this.cachedAt,
    this.isStale = false,
  });

  CachedRates copyWith({
    List<LandRate>? rates,
    DateTime? cachedAt,
    bool? isStale,
  }) =>
      CachedRates(
        rates: rates ?? this.rates,
        cachedAt: cachedAt ?? this.cachedAt,
        isStale: isStale ?? this.isStale,
      );

  Map<String, dynamic> toJson() => {
        'rates': rates.map((r) => r.toJson()).toList(),
        'cachedAt': cachedAt.toIso8601String(),
        'isStale': isStale,
      };

  factory CachedRates.fromJson(Map<String, dynamic> json) => CachedRates(
        rates: (json['rates'] as List)
            .map((r) => LandRate.fromJson(r as Map<String, dynamic>))
            .toList(),
        cachedAt: DateTime.parse(json['cachedAt'] as String),
        isStale: json['isStale'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [rates, cachedAt, isStale];
}
