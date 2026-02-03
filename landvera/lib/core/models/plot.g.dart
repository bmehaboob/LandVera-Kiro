// GENERATED CODE - Manually written Hive type adapters

part of 'plot.dart';

// Type IDs:
// 10 - PlotType
// 11 - Plot

class PlotTypeAdapter extends TypeAdapter<PlotType> {
  @override
  final int typeId = 10;

  @override
  PlotType read(BinaryReader reader) {
    final index = reader.readByte();
    return PlotType.values[index];
  }

  @override
  void write(BinaryWriter writer, PlotType obj) {
    writer.writeByte(obj.index);
  }
}

class PlotAdapter extends TypeAdapter<Plot> {
  @override
  final int typeId = 11;

  @override
  Plot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Plot(
      plotCode: fields[0] as String,
      township: fields[1] as String,
      colony: fields[2] as String,
      block: fields[3] as String,
      plotNo: fields[4] as String,
      subCategory: fields[5] as String,
      ownerName: fields[6] as String?,
      area: fields[7] as double,
      latitude: fields[8] as double,
      longitude: fields[9] as double,
      geometryCoords: (fields[10] as List)
          .map((e) => (e as List).cast<double>())
          .toList(),
      plotType: fields[11] as PlotType,
      attributes: Map<String, dynamic>.from(fields[12] as Map),
      lastUpdated: fields[13] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Plot obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.plotCode)
      ..writeByte(1)
      ..write(obj.township)
      ..writeByte(2)
      ..write(obj.colony)
      ..writeByte(3)
      ..write(obj.block)
      ..writeByte(4)
      ..write(obj.plotNo)
      ..writeByte(5)
      ..write(obj.subCategory)
      ..writeByte(6)
      ..write(obj.ownerName)
      ..writeByte(7)
      ..write(obj.area)
      ..writeByte(8)
      ..write(obj.latitude)
      ..writeByte(9)
      ..write(obj.longitude)
      ..writeByte(10)
      ..write(obj.geometryCoords)
      ..writeByte(11)
      ..write(obj.plotType)
      ..writeByte(12)
      ..write(obj.attributes)
      ..writeByte(13)
      ..write(obj.lastUpdated);
  }
}
