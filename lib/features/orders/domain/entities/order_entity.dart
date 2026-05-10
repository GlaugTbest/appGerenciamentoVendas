import 'dart:convert';

enum PaymentMethod { pix, cash, card, other }

enum PaymentStatus { pending, paid, cancelled }

extension PaymentMethodExt on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.pix: return 'PIX';
      case PaymentMethod.cash: return 'Dinheiro';
      case PaymentMethod.card: return 'Cartão';
      case PaymentMethod.other: return 'Outro';
    }
  }
}

extension PaymentStatusExt on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.pending: return 'Pendente';
      case PaymentStatus.paid: return 'Pago';
      case PaymentStatus.cancelled: return 'Cancelado';
    }
  }
}

// Item de estoque vinculado a um pedido
class OrderStockItem {
  final String productId;
  final String productName;
  final String emoji;
  final int quantity;

  const OrderStockItem({
    required this.productId,
    required this.productName,
    required this.emoji,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'productName': productName,
        'emoji': emoji,
        'quantity': quantity,
      };

  factory OrderStockItem.fromJson(Map<String, dynamic> json) => OrderStockItem(
        productId: json['productId'] as String,
        productName: json['productName'] as String,
        emoji: (json['emoji'] as String?) ?? '📦',
        quantity: (json['quantity'] as int?) ?? 0,
      );

  static List<OrderStockItem> listFromJson(String? json) {
    if (json == null || json.isEmpty) return [];
    try {
      final list = jsonDecode(json) as List<dynamic>;
      return list
          .map((e) => OrderStockItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static String? listToJson(List<OrderStockItem>? items) {
    if (items == null || items.isEmpty) return null;
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }
}

class OrderEntity {
  final String id;
  final String userId;
  final String customerName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? pixPaymentId;
  final List<OrderStockItem>? stockItems;

  const OrderEntity({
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
    this.stockItems,
  });

  OrderEntity copyWith({
    String? customerName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    String? notes,
    DateTime? updatedAt,
    String? pixPaymentId,
    List<OrderStockItem>? stockItems,
  }) {
    return OrderEntity(
      id: id,
      userId: userId,
      customerName: customerName ?? this.customerName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pixPaymentId: pixPaymentId ?? this.pixPaymentId,
      stockItems: stockItems ?? this.stockItems,
    );
  }
}
