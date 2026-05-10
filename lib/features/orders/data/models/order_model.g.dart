// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

part of 'order_model.dart';

class OrderModelAdapter extends TypeAdapter<OrderModel> {
  @override
  final int typeId = 0;

  @override
  OrderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OrderModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      customerName: fields[2] as String,
      quantity: fields[3] as int,
      unitPrice: fields[4] as double,
      totalPrice: fields[5] as double,
      paymentMethod: fields[6] as String,
      paymentStatus: fields[7] as String,
      notes: fields[8] as String?,
      createdAt: fields[9] as DateTime,
      updatedAt: fields[10] as DateTime?,
      pixPaymentId: fields[11] as String?,
      stockItemsJson: fields[12] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, OrderModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.userId)
      ..writeByte(2)..write(obj.customerName)
      ..writeByte(3)..write(obj.quantity)
      ..writeByte(4)..write(obj.unitPrice)
      ..writeByte(5)..write(obj.totalPrice)
      ..writeByte(6)..write(obj.paymentMethod)
      ..writeByte(7)..write(obj.paymentStatus)
      ..writeByte(8)..write(obj.notes)
      ..writeByte(9)..write(obj.createdAt)
      ..writeByte(10)..write(obj.updatedAt)
      ..writeByte(11)..write(obj.pixPaymentId)
      ..writeByte(12)..write(obj.stockItemsJson);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
