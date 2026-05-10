import '../../../../core/errors/failures.dart';
import '../entities/pix_entity.dart';

abstract class PixRepository {
  Future<({PixEntity? data, Failure? failure})> createPixPayment({
    required String orderId,
    required double amount,
    required String description,
    required String payerEmail,
  });
  Future<({PixEntity? data, Failure? failure})> getPaymentStatus(
      String paymentId);
}
