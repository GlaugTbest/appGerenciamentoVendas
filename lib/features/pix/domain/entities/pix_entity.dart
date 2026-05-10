enum PixStatus { pending, approved, rejected, cancelled }

extension PixStatusExt on PixStatus {
  String get label {
    switch (this) {
      case PixStatus.pending: return 'Aguardando pagamento';
      case PixStatus.approved: return 'Pagamento confirmado';
      case PixStatus.rejected: return 'Pagamento rejeitado';
      case PixStatus.cancelled: return 'Pagamento cancelado';
    }
  }

  bool get isApproved => this == PixStatus.approved;
  bool get isPending => this == PixStatus.pending;
}

class PixEntity {
  final String id;
  final String orderId;
  final double amount;
  final String qrCode;
  final String qrCodeBase64;
  final String ticketUrl;
  final PixStatus status;
  final DateTime expiresAt;
  final DateTime createdAt;

  const PixEntity({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.qrCode,
    required this.qrCodeBase64,
    required this.ticketUrl,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
  });

  PixEntity copyWith({PixStatus? status}) {
    return PixEntity(
      id: id,
      orderId: orderId,
      amount: amount,
      qrCode: qrCode,
      qrCodeBase64: qrCodeBase64,
      ticketUrl: ticketUrl,
      status: status ?? this.status,
      expiresAt: expiresAt,
      createdAt: createdAt,
    );
  }
}
