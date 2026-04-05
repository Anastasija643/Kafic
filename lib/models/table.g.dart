// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'table.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CafeTableAdapter extends TypeAdapter<CafeTable> {
  @override
  final int typeId = 3;

  @override
  CafeTable read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CafeTable(
      id: fields[0] as int,
      number: fields[1] as int,
      positionX: fields[2] as int,
      positionY: fields[3] as int,
      isOccupied: fields[4] as bool,
      waiterId: fields[5] as String?,
      occupiedSince: fields[6] as DateTime?,
      orders: (fields[7] as List).cast<OrderItem>(),
      totalAmount: fields[8] as double,
    );
  }

  @override
  void write(BinaryWriter writer, CafeTable obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.number)
      ..writeByte(2)
      ..write(obj.positionX)
      ..writeByte(3)
      ..write(obj.positionY)
      ..writeByte(4)
      ..write(obj.isOccupied)
      ..writeByte(5)
      ..write(obj.waiterId)
      ..writeByte(6)
      ..write(obj.occupiedSince)
      ..writeByte(7)
      ..write(obj.orders)
      ..writeByte(8)
      ..write(obj.totalAmount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CafeTableAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
