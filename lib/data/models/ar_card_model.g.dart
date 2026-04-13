// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ar_card_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ARCardModelAdapter extends TypeAdapter<ARCardModel> {
  @override
  final int typeId = 0;

  @override
  ARCardModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ARCardModel(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String,
      imagePath: fields[3] as String,
      capturedAt: fields[4] as DateTime,
      category: fields[5] as String,
      isCaptured: fields[6] as bool,
      rotation: fields[7] as double,
    );
  }

  @override
  void write(BinaryWriter writer, ARCardModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.imagePath)
      ..writeByte(4)
      ..write(obj.capturedAt)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.isCaptured)
      ..writeByte(7)
      ..write(obj.rotation);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ARCardModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
