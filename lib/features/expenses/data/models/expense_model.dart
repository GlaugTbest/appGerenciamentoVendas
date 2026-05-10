import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/expense_entity.dart';

part 'expense_model.g.dart';

@HiveType(typeId: 1)
class ExpenseModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String userId;
  @HiveField(2) final String productName;
  @HiveField(3) final double quantity;
  @HiveField(4) final double unitPrice;
  @HiveField(5) final double totalPrice;
  @HiveField(6) final String category;
  @HiveField(7) final DateTime purchaseDate;
  @HiveField(8) final String? notes;
  @HiveField(9) final DateTime createdAt;

  ExpenseModel({
    required this.id,
    required this.userId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.category,
    required this.purchaseDate,
    this.notes,
    required this.createdAt,
  });

  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ExpenseModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      productName: data['productName'] ?? '',
      quantity: (data['quantity'] ?? 0.0).toDouble(),
      unitPrice: (data['unitPrice'] ?? 0.0).toDouble(),
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
      category: data['category'] ?? 'other',
      purchaseDate: (data['purchaseDate'] as Timestamp).toDate(),
      notes: data['notes'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'productName': productName,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'totalPrice': totalPrice,
        'category': category,
        'purchaseDate': Timestamp.fromDate(purchaseDate),
        'notes': notes,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory ExpenseModel.fromEntity(ExpenseEntity entity) => ExpenseModel(
        id: entity.id,
        userId: entity.userId,
        productName: entity.productName,
        quantity: entity.quantity,
        unitPrice: entity.unitPrice,
        totalPrice: entity.totalPrice,
        category: entity.category.name,
        purchaseDate: entity.purchaseDate,
        notes: entity.notes,
        createdAt: entity.createdAt,
      );

  ExpenseEntity toEntity() => ExpenseEntity(
        id: id,
        userId: userId,
        productName: productName,
        quantity: quantity,
        unitPrice: unitPrice,
        totalPrice: totalPrice,
        category: ExpenseCategory.values.firstWhere(
          (e) => e.name == category,
          orElse: () => ExpenseCategory.other,
        ),
        purchaseDate: purchaseDate,
        notes: notes,
        createdAt: createdAt,
      );
}
