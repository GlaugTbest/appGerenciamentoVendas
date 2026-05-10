import '../../../../core/errors/failures.dart';
import '../entities/order_entity.dart';

abstract class OrdersRepository {
  Future<({OrderEntity? data, Failure? failure})> createOrder(OrderEntity order);
  Future<({List<OrderEntity>? data, Failure? failure})> getOrders(
    String userId, {
    DateTime? from,
    DateTime? to,
  });
  Future<({OrderEntity? data, Failure? failure})> updateOrder(OrderEntity order);
  Future<Failure?> deleteOrder(String orderId);
  Stream<List<OrderEntity>> watchOrders(String userId);
  Future<Failure?> updatePaymentStatus(
    String orderId,
    PaymentStatus status, {
    String? pixId,
  });
}
