import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/order_model.dart';

abstract class OrdersRemoteDatasource {
  Future<OrderModel> createOrder(OrderModel order);
  Future<List<OrderModel>> getOrders(String userId, {DateTime? from, DateTime? to});
  Future<OrderModel> updateOrder(OrderModel order);
  Future<void> deleteOrder(String orderId);
  Stream<List<OrderModel>> watchOrders(String userId);
  Future<void> updatePaymentStatus(String orderId, String status, {String? pixId});
}

class OrdersRemoteDatasourceImpl implements OrdersRemoteDatasource {
  final FirebaseFirestore _firestore;

  OrdersRemoteDatasourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _collection =>
      _firestore.collection(AppConstants.ordersCollection);

  @override
  Future<OrderModel> createOrder(OrderModel order) async {
    try {
      final docRef = _collection.doc(order.id);
      await docRef.set(order.toFirestore());
      return order;
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao criar pedido');
    }
  }

  @override
  Future<List<OrderModel>> getOrders(
    String userId, {
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      Query query = _collection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true);

      if (from != null) {
        query = query.where('createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(from));
      }
      if (to != null) {
        query = query.where('createdAt',
            isLessThanOrEqualTo: Timestamp.fromDate(to));
      }

      final snapshot = await query.get();
      return snapshot.docs.map((d) => OrderModel.fromFirestore(d)).toList();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao buscar pedidos');
    }
  }

  @override
  Future<OrderModel> updateOrder(OrderModel order) async {
    try {
      await _collection.doc(order.id).update(order.toFirestore());
      return order;
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao atualizar pedido');
    }
  }

  @override
  Future<void> deleteOrder(String orderId) async {
    try {
      await _collection.doc(orderId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao excluir pedido');
    }
  }

  @override
  Stream<List<OrderModel>> watchOrders(String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map((d) => OrderModel.fromFirestore(d)).toList());
  }

  @override
  Future<void> updatePaymentStatus(
    String orderId,
    String status, {
    String? pixId,
  }) async {
    try {
      final data = {
        'paymentStatus': status,
        'updatedAt': Timestamp.now(),
        'pixPaymentId': ?pixId,
      };
      await _collection.doc(orderId).update(data);
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao atualizar status');
    }
  }
}
