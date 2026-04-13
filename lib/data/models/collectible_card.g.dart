// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collectible_card.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CollectibleCardAdapter extends TypeAdapter<CollectibleCard> {
  @override
  final int typeId = 1;

  @override
  CollectibleCard read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CollectibleCard(
      id: fields[0] as String,
      name: fields[1] as String,
      imagePath: fields[2] as String,
      capturedAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CollectibleCard obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.imagePath)
      ..writeByte(3)
      ..write(obj.capturedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollectibleCardAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
