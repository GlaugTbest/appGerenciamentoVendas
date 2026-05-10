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
    );
  }
}
