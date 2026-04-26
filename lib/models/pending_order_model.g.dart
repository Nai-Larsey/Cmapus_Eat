// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_order_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PendingOrderAdapter extends TypeAdapter<PendingOrder> {
  @override
  final int typeId = 1;

  @override
  PendingOrder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PendingOrder(
      userId: fields[0] as String,
      items: (fields[1] as List)
          .map((dynamic e) => (e as Map).cast<dynamic, dynamic>())
          .toList(),
      totalPrice: fields[2] as double,
      createdAt: fields[3] as DateTime,
      cafeteria: fields[4] as String,
      syncStatus: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PendingOrder obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.userId)
      ..writeByte(1)
      ..write(obj.items)
      ..writeByte(2)
      ..write(obj.totalPrice)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.cafeteria)
      ..writeByte(5)
      ..write(obj.syncStatus);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingOrderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
