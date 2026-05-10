// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

part of 'expense_model.dart';

class ExpenseModelAdapter extends TypeAdapter<ExpenseModel> {
  @override
  final int typeId = 1;

  @override
  ExpenseModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ExpenseModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      productName: fields[2] as String,
      quantity: fields[3] as double,
      unitPrice: fields[4] as double,
      totalPrice: fields[5] as double,
      category: fields[6] as String,
      purchaseDate: fields[7] as DateTime,
      notes: fields[8] as String?,
      createdAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ExpenseModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.userId)
      ..writeByte(2)..write(obj.productName)
      ..writeByte(3)..write(obj.quantity)
      ..writeByte(4)..write(obj.unitPrice)
      ..writeByte(5)..write(obj.totalPrice)
      ..writeByte(6)..write(obj.category)
      ..writeByte(7)..write(obj.purchaseDate)
      ..writeByte(8)..write(obj.notes)
      ..writeByte(9)..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
