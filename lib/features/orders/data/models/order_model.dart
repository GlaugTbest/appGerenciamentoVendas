import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/order_entity.dart';

part 'order_model.g.dart';

@HiveType(typeId: 0)
class OrderModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String userId;
  @HiveField(2) final String customerName;
  @HiveField(3) final int quantity;
  @HiveField(4) final double unitPrice;
  @HiveField(5) final double totalPrice;
  @HiveField(6) final String paymentMethod;
  @HiveField(7) final String paymentStatus;
  @HiveField(8) final String? notes;
  @HiveField(9) final DateTime createdAt;
  @HiveField(10) final DateTime? updatedAt;
  @HiveField(11) final String? pixPaymentId;
  @HiveField(12) final String? stockItemsJson;

  OrderModel({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.paymentMethod,
    required this.paymentStatus,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.pixPaymentId,
    this.stockItemsJson,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      customerName: data['customerName'] ?? '',
      quantity: data['quantity'] ?? 0,
      unitPrice: (data['unitPrice'] ?? 0.0).toDouble(),
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
      paymentMethod: data['paymentMethod'] ?? 'cash',
      paymentStatus: data['paymentStatus'] ?? 'pending',
      notes: data['notes'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      pixPaymentId: data['pixPaymentId'],
      stockItemsJson: data['stockItemsJson'],
    );
  }

  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'customerName': customerName,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'totalPrice': totalPrice,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'notes': notes,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
        'pixPaymentId': pixPaymentId,
        'stockItemsJson': stockItemsJson,
      };

  factory OrderModel.fromEntity(OrderEntity entity) => OrderModel(
        id: entity.id,
        userId: entity.userId,
        customerName: entity.customerName,
        quantity: entity.quantity,
        unitPrice: entity.unitPrice,
        totalPrice: entity.totalPrice,
        paymentMethod: entity.paymentMethod.name,
        paymentStatus: entity.paymentStatus.name,
        notes: entity.notes,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
        pixPaymentId: entity.pixPaymentId,
        stockItemsJson: OrderStockItem.listToJson(entity.stockItems),
      );

  OrderEntity toEntity() => OrderEntity(
        id: id,
        userId: userId,
        customerName: customerName,
        quantity: quantity,
        unitPrice: unitPrice,
        totalPrice: totalPrice,
        paymentMethod: PaymentMethod.values.firstWhere(
          (e) => e.name == paymentMethod,
          orElse: () => PaymentMethod.cash,
        ),
        paymentStatus: PaymentStatus.values.firstWhere(
          (e) => e.name == paymentStatus,
          orElse: () => PaymentStatus.pending,
        ),
        notes: notes,
        createdAt: createdAt,
        updatedAt: updatedAt,
        pixPaymentId: pixPaymentId,
        stockItems: OrderStockItem.listFromJson(stockItemsJson),
      );
}
