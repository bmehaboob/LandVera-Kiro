// GENERATED CODE - Manually written Hive type adapters

part of 'listing.dart';

// Type IDs:
// 20 - PropertyType
// 21 - ListingStatus
// 22 - SellerInfo
// 23 - Listing

class PropertyTypeAdapter extends TypeAdapter<PropertyType> {
  @override
  final int typeId = 20;

  @override
  PropertyType read(BinaryReader reader) {
    final index = reader.readByte();
    return PropertyType.values[index];
  }

  @override
  void write(BinaryWriter writer, PropertyType obj) {
    writer.writeByte(obj.index);
  }
}

class ListingStatusAdapter extends TypeAdapter<ListingStatus> {
  @override
  final int typeId = 21;

  @override
  ListingStatus read(BinaryReader reader) {
    final index = reader.readByte();
    return ListingStatus.values[index];
  }

  @override
  void write(BinaryWriter writer, ListingStatus obj) {
    writer.writeByte(obj.index);
  }
}

class SellerInfoAdapter extends TypeAdapter<SellerInfo> {
  @override
  final int typeId = 22;

  @override
  SellerInfo read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SellerInfo(
      name: fields[0] as String,
      phone: fields[1] as String?,
      isVerified: fields[2] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, SellerInfo obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.phone)
      ..writeByte(2)
      ..write(obj.isVerified);
  }
}

class ListingAdapter extends TypeAdapter<Listing> {
  @override
  final int typeId = 23;

  @override
  Listing read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Listing(
      listingId: fields[0] as String,
      plotCode: fields[1] as String?,
      title: fields[2] as String,
      description: fields[3] as String,
      price: fields[4] as double,
      area: fields[5] as double,
      propertyType: fields[6] as PropertyType,
      latitude: fields[7] as double,
      longitude: fields[8] as double,
      address: fields[9] as String,
      imageUrls: (fields[10] as List).cast<String>(),
      sellerId: fields[11] as String,
      sellerInfo: fields[12] as SellerInfo,
      status: fields[13] as ListingStatus,
      views: fields[14] as int? ?? 0,
      interests: fields[15] as int? ?? 0,
      createdAt: fields[16] as DateTime,
      expiresAt: fields[17] as DateTime?,
      rejectionReason: fields[18] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Listing obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.listingId)
      ..writeByte(1)
      ..write(obj.plotCode)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.price)
      ..writeByte(5)
      ..write(obj.area)
      ..writeByte(6)
      ..write(obj.propertyType)
      ..writeByte(7)
      ..write(obj.latitude)
      ..writeByte(8)
      ..write(obj.longitude)
      ..writeByte(9)
      ..write(obj.address)
      ..writeByte(10)
      ..write(obj.imageUrls)
      ..writeByte(11)
      ..write(obj.sellerId)
      ..writeByte(12)
      ..write(obj.sellerInfo)
      ..writeByte(13)
      ..write(obj.status)
      ..writeByte(14)
      ..write(obj.views)
      ..writeByte(15)
      ..write(obj.interests)
      ..writeByte(16)
      ..write(obj.createdAt)
      ..writeByte(17)
      ..write(obj.expiresAt)
      ..writeByte(18)
      ..write(obj.rejectionReason);
  }
}
