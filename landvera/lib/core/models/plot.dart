import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:latlong2/latlong.dart';

part 'plot.g.dart';

/// Plot type classification
@HiveType(typeId: 10)
enum PlotType {
  @HiveField(0)
  residential,
  @HiveField(1)
  commercial,
  @HiveField(2)
  mixedUse,
}

/// Plot model representing a land parcel
@HiveType(typeId: 11)
class Plot extends Equatable {
  @HiveField(0)
  final String plotCode;

  @HiveField(1)
  final String township;

  @HiveField(2)
  final String colony;

  @HiveField(3)
  final String block;

  @HiveField(4)
  final String plotNo;

  @HiveField(5)
  final String subCategory;

  @HiveField(6)
  final String? ownerName;

  @HiveField(7)
  final double area;

  @HiveField(8)
  final double latitude;

  @HiveField(9)
  final double longitude;

  @HiveField(10)
  final List<List<double>> geometryCoords;

  @HiveField(11)
  final PlotType plotType;

  @HiveField(12)
  final Map<String, dynamic> attributes;

  @HiveField(13)
  final DateTime lastUpdated;

  const Plot({
    required this.plotCode,
    required this.township,
    required this.colony,
    required this.block,
    required this.plotNo,
    required this.subCategory,
    this.ownerName,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.geometryCoords,
    required this.plotType,
    required this.attributes,
    required this.lastUpdated,
  });

  /// Get location as LatLng
  LatLng get location => LatLng(latitude, longitude);

  /// Get geometry as list of LatLng (polygon coordinates)
  List<LatLng> get geometry =>
      geometryCoords.map((c) => LatLng(c[0], c[1])).toList();

  Plot copyWith({
    String? plotCode,
    String? township,
    String? colony,
    String? block,
    String? plotNo,
    String? subCategory,
    String? ownerName,
    double? area,
    double? latitude,
    double? longitude,
    List<List<double>>? geometryCoords,
    PlotType? plotType,
    Map<String, dynamic>? attributes,
    DateTime? lastUpdated,
  }) =>
      Plot(
        plotCode: plotCode ?? this.plotCode,
        township: township ?? this.township,
        colony: colony ?? this.colony,
        block: block ?? this.block,
        plotNo: plotNo ?? this.plotNo,
        subCategory: subCategory ?? this.subCategory,
        ownerName: ownerName ?? this.ownerName,
        area: area ?? this.area,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        geometryCoords: geometryCoords ?? this.geometryCoords,
        plotType: plotType ?? this.plotType,
        attributes: attributes ?? this.attributes,
        lastUpdated: lastUpdated ?? this.lastUpdated,
      );

  Map<String, dynamic> toJson() => {
        'plotCode': plotCode,
        'township': township,
        'colony': colony,
        'block': block,
        'plotNo': plotNo,
        'subCategory': subCategory,
        'ownerName': ownerName,
        'area': area,
        'location': {'lat': latitude, 'lng': longitude},
        'geometry': geometryCoords,
        'plotType': plotType.name,
        'attributes': attributes,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory Plot.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>;
    final geometry = (json['geometry'] as List)
        .map((c) => (c as List).map((v) => (v as num).toDouble()).toList())
        .toList();

    return Plot(
      plotCode: json['plotCode'] as String,
      township: json['township'] as String,
      colony: json['colony'] as String,
      block: json['block'] as String,
      plotNo: json['plotNo'] as String,
      subCategory: json['subCategory'] as String,
      ownerName: json['ownerName'] as String?,
      area: (json['area'] as num).toDouble(),
      latitude: (location['lat'] as num).toDouble(),
      longitude: (location['lng'] as num).toDouble(),
      geometryCoords: geometry,
      plotType: PlotType.values.firstWhere(
        (e) => e.name == json['plotType'],
        orElse: () => PlotType.residential,
      ),
      attributes: Map<String, dynamic>.from(json['attributes'] as Map),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );
  }

  @override
  List<Object?> get props => [
        plotCode,
        township,
        colony,
        block,
        plotNo,
        subCategory,
        ownerName,
        area,
        latitude,
        longitude,
        geometryCoords,
        plotType,
        attributes,
        lastUpdated,
      ];
}

/// Search criteria for plots
class PlotSearchCriteria extends Equatable {
  final String? plotCode;
  final String? township;
  final String? colony;
  final String? block;
  final String? subCategory;
  final PlotType? plotType;
  final double? minLat;
  final double? maxLat;
  final double? minLng;
  final double? maxLng;

  const PlotSearchCriteria({
    this.plotCode,
    this.township,
    this.colony,
    this.block,
    this.subCategory,
    this.plotType,
    this.minLat,
    this.maxLat,
    this.minLng,
    this.maxLng,
  });

  bool get hasBounds =>
      minLat != null && maxLat != null && minLng != null && maxLng != null;

  PlotSearchCriteria copyWith({
    String? plotCode,
    String? township,
    String? colony,
    String? block,
    String? subCategory,
    PlotType? plotType,
    double? minLat,
    double? maxLat,
    double? minLng,
    double? maxLng,
  }) =>
      PlotSearchCriteria(
        plotCode: plotCode ?? this.plotCode,
        township: township ?? this.township,
        colony: colony ?? this.colony,
        block: block ?? this.block,
        subCategory: subCategory ?? this.subCategory,
        plotType: plotType ?? this.plotType,
        minLat: minLat ?? this.minLat,
        maxLat: maxLat ?? this.maxLat,
        minLng: minLng ?? this.minLng,
        maxLng: maxLng ?? this.maxLng,
      );

  Map<String, dynamic> toJson() => {
        if (plotCode != null) 'plotCode': plotCode,
        if (township != null) 'township': township,
        if (colony != null) 'colony': colony,
        if (block != null) 'block': block,
        if (subCategory != null) 'subCategory': subCategory,
        if (plotType != null) 'plotType': plotType!.name,
        if (minLat != null) 'minLat': minLat,
        if (maxLat != null) 'maxLat': maxLat,
        if (minLng != null) 'minLng': minLng,
        if (maxLng != null) 'maxLng': maxLng,
      };

  factory PlotSearchCriteria.fromJson(Map<String, dynamic> json) =>
      PlotSearchCriteria(
        plotCode: json['plotCode'] as String?,
        township: json['township'] as String?,
        colony: json['colony'] as String?,
        block: json['block'] as String?,
        subCategory: json['subCategory'] as String?,
        plotType: json['plotType'] != null
            ? PlotType.values.firstWhere(
                (e) => e.name == json['plotType'],
                orElse: () => PlotType.residential,
              )
            : null,
        minLat: (json['minLat'] as num?)?.toDouble(),
        maxLat: (json['maxLat'] as num?)?.toDouble(),
        minLng: (json['minLng'] as num?)?.toDouble(),
        maxLng: (json['maxLng'] as num?)?.toDouble(),
      );

  @override
  List<Object?> get props => [
        plotCode,
        township,
        colony,
        block,
        subCategory,
        plotType,
        minLat,
        maxLat,
        minLng,
        maxLng,
      ];
}
