import '../../domain/entities/pix_entity.dart';

class PixModel {
  final String id;
  final String orderId;
  final double amount;
  final String qrCode;
  final String qrCodeBase64;
  final String ticketUrl;
  final String status;
  final DateTime expiresAt;
  final DateTime createdAt;

  const PixModel({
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

  factory PixModel.fromMercadoPago(
      Map<String, dynamic> data, String orderId) {
    final pixInfo = data['point_of_interaction']?['transaction_data'] ?? {};
    return PixModel(
      id: data['id'].toString(),
      orderId: orderId,
      amount: (data['transaction_amount'] ?? 0.0).toDouble(),
      qrCode: pixInfo['qr_code'] ?? '',
      qrCodeBase64: pixInfo['qr_code_base64'] ?? '',
      ticketUrl: pixInfo['ticket_url'] ?? '',
      status: data['status'] ?? 'pending',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
      createdAt: data['date_created'] != null
          ? DateTime.parse(data['date_created'])
          : DateTime.now(),
    );
  }

  factory PixModel.mock({required String orderId, required double amount}) {
    final amountStr = amount.toStringAsFixed(2);
    return PixModel(
      id: 'MOCK-${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      amount: amount,
      qrCode:
          '00020126580014BR.GOV.BCB.PIX013611111111-2222-3333-4444-5555555555555204000053039865406'
          '$amountStr'
          '5802BR5925DOCE CONTROLE TESTE    6009SAO PAULO62070503***6304ABCD',
      qrCodeBase64: '',
      ticketUrl: '',
      status: 'pending',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
      createdAt: DateTime.now(),
    );
  }

  factory PixModel.fromMercadoPagoStatus(Map<String, dynamic> data) {
    return PixModel(
      id: data['id'].toString(),
      orderId: data['external_reference'] ?? '',
      amount: (data['transaction_amount'] ?? 0.0).toDouble(),
      qrCode: '',
      qrCodeBase64: '',
      ticketUrl: '',
      status: data['status'] ?? 'pending',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
      createdAt: data['date_created'] != null
          ? DateTime.parse(data['date_created'])
          : DateTime.now(),
    );
  }

  PixEntity toEntity() => PixEntity(
        id: id,
        orderId: orderId,
        amount: amount,
        qrCode: qrCode,
        qrCodeBase64: qrCodeBase64,
        ticketUrl: ticketUrl,
        status: _mapStatus(status),
        expiresAt: expiresAt,
        createdAt: createdAt,
      );

  static PixStatus _mapStatus(String status) {
    switch (status) {
      case 'approved': return PixStatus.approved;
      case 'rejected': return PixStatus.rejected;
      case 'cancelled': return PixStatus.cancelled;
      default: return PixStatus.pending;
    }
  }
}
