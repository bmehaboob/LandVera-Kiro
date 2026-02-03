import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'listing.g.dart';

/// Property type classification
@HiveType(typeId: 20)
enum PropertyType {
  @HiveField(0)
  plot,
  @HiveField(1)
  house,
  @HiveField(2)
  apartment,
  @HiveField(3)
  commercial,
  @HiveField(4)
  agricultural,
}

/// Listing status
@HiveType(typeId: 21)
enum ListingStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  approved,
  @HiveField(2)
  rejected,
  @HiveField(3)
  sold,
  @HiveField(4)
  expired,
}

/// Seller information
@HiveType(typeId: 22)
class SellerInfo extends Equatable {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String? phone;

  @HiveField(2)
  final bool isVerified;

  const SellerInfo({
    required this.name,
    this.phone,
    this.isVerified = false,
  });

  SellerInfo copyWith({
    String? name,
    String? phone,
    bool? isVerified,
  }) =>
      SellerInfo(
        name: name ?? this.name,
        phone: phone ?? this.phone,
        isVerified: isVerified ?? this.isVerified,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'isVerified': isVerified,
      };

  factory SellerInfo.fromJson(Map<String, dynamic> json) => SellerInfo(
        name: json['name'] as String,
        phone: json['phone'] as String?,
        isVerified: json['isVerified'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [name, phone, isVerified];
}

/// Listing model for marketplace
@HiveType(typeId: 23)
class Listing extends Equatable {
  @HiveField(0)
  final String listingId;

  @HiveField(1)
  final String? plotCode;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final double price;

  @HiveField(5)
  final double area;

  @HiveField(6)
  final PropertyType propertyType;

  @HiveField(7)
  final double latitude;

  @HiveField(8)
  final double longitude;

  @HiveField(9)
  final String address;

  @HiveField(10)
  final List<String> imageUrls;

  @HiveField(11)
  final String sellerId;

  @HiveField(12)
  final SellerInfo sellerInfo;

  @HiveField(13)
  final ListingStatus status;

  @HiveField(14)
  final int views;

  @HiveField(15)
  final int interests;

  @HiveField(16)
  final DateTime createdAt;

  @HiveField(17)
  final DateTime? expiresAt;

  @HiveField(18)
  final String? rejectionReason;

  const Listing({
    required this.listingId,
    this.plotCode,
    required this.title,
    required this.description,
    required this.price,
    required this.area,
    required this.propertyType,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.imageUrls,
    required this.sellerId,
    required this.sellerInfo,
    required this.status,
    this.views = 0,
    this.interests = 0,
    required this.createdAt,
    this.expiresAt,
    this.rejectionReason,
  });

  Listing copyWith({
    String? listingId,
    String? plotCode,
    String? title,
    String? description,
    double? price,
    double? area,
    PropertyType? propertyType,
    double? latitude,
    double? longitude,
    String? address,
    List<String>? imageUrls,
    String? sellerId,
    SellerInfo? sellerInfo,
    ListingStatus? status,
    int? views,
    int? interests,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? rejectionReason,
  }) =>
      Listing(
        listingId: listingId ?? this.listingId,
        plotCode: plotCode ?? this.plotCode,
        title: title ?? this.title,
        description: description ?? this.description,
        price: price ?? this.price,
        area: area ?? this.area,
        propertyType: propertyType ?? this.propertyType,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        address: address ?? this.address,
        imageUrls: imageUrls ?? this.imageUrls,
        sellerId: sellerId ?? this.sellerId,
        sellerInfo: sellerInfo ?? this.sellerInfo,
        status: status ?? this.status,
        views: views ?? this.views,
        interests: interests ?? this.interests,
        createdAt: createdAt ?? this.createdAt,
        expiresAt: expiresAt ?? this.expiresAt,
        rejectionReason: rejectionReason ?? this.rejectionReason,
      );

  Map<String, dynamic> toJson() => {
        'listingId': listingId,
        'plotCode': plotCode,
        'title': title,
        'description': description,
        'price': price,
        'area': area,
        'propertyType': propertyType.name,
        'location': {'lat': latitude, 'lng': longitude},
        'address': address,
        'imageUrls': imageUrls,
        'sellerId': sellerId,
        'sellerInfo': sellerInfo.toJson(),
        'status': status.name,
        'views': views,
        'interests': interests,
        'createdAt': createdAt.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
        'rejectionReason': rejectionReason,
      };

  factory Listing.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>;
    return Listing(
      listingId: json['listingId'] as String,
      plotCode: json['plotCode'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      area: (json['area'] as num).toDouble(),
      propertyType: PropertyType.values.firstWhere(
        (e) => e.name == json['propertyType'],
        orElse: () => PropertyType.plot,
      ),
      latitude: (location['lat'] as num).toDouble(),
      longitude: (location['lng'] as num).toDouble(),
      address: json['address'] as String,
      imageUrls: (json['imageUrls'] as List).cast<String>(),
      sellerId: json['sellerId'] as String,
      sellerInfo: SellerInfo.fromJson(json['sellerInfo'] as Map<String, dynamic>),
      status: ListingStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ListingStatus.pending,
      ),
      views: json['views'] as int? ?? 0,
      interests: json['interests'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      rejectionReason: json['rejectionReason'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        listingId,
        plotCode,
        title,
        description,
        price,
        area,
        propertyType,
        latitude,
        longitude,
        address,
        imageUrls,
        sellerId,
        sellerInfo,
        status,
        views,
        interests,
        createdAt,
        expiresAt,
        rejectionReason,
      ];
}
