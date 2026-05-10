import 'package:uuid/uuid.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_local_datasource.dart';
import '../datasources/orders_remote_datasource.dart';
import '../models/order_model.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersRemoteDatasource _remote;
  final OrdersLocalDatasource _local;
  final NetworkInfo _network;
  final Uuid _uuid;

  OrdersRepositoryImpl({
    required OrdersRemoteDatasource remote,
    required OrdersLocalDatasource local,
    required NetworkInfo network,
    Uuid? uuid,
  })  : _remote = remote,
        _local = local,
        _network = network,
        _uuid = uuid ?? const Uuid();

  @override
  Future<({OrderEntity? data, Failure? failure})> createOrder(
      OrderEntity order) async {
    try {
      final model = OrderModel.fromEntity(
        order.copyWith(),
      );
      // Assign ID
      final withId = OrderModel(
        id: _uuid.v4(),
        userId: model.userId,
        customerName: model.customerName,
        quantity: model.quantity,
        unitPrice: model.unitPrice,
        totalPrice: model.totalPrice,
        paymentMethod: model.paymentMethod,
        paymentStatus: model.paymentStatus,
        notes: model.notes,
        createdAt: model.createdAt,
        updatedAt: model.updatedAt,
        pixPaymentId: model.pixPaymentId,
      );

      await _local.cacheOrder(withId);

      if (await _network.isConnected) {
        await _remote.createOrder(withId);
      }

      return (data: withId.toEntity(), failure: null);
    } on ServerException catch (e) {
      return (data: null, failure: ServerFailure(message: e.message));
    } on CacheException catch (e) {
      return (data: null, failure: CacheFailure(message: e.message));
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<({List<OrderEntity>? data, Failure? failure})> getOrders(
    String userId, {
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      if (await _network.isConnected) {
        final models = await _remote.getOrders(userId, from: from, to: to);
        await _local.cacheOrders(models);
        return (data: models.map((m) => m.toEntity()).toList(), failure: null);
      } else {
        final cached = await _local.getCachedOrders();
        return (data: cached.map((m) => m.toEntity()).toList(), failure: null);
      }
    } on ServerException catch (e) {
      try {
        final cached = await _local.getCachedOrders();
        return (data: cached.map((m) => m.toEntity()).toList(), failure: null);
      } catch (_) {
        return (data: null, failure: ServerFailure(message: e.message));
      }
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<({OrderEntity? data, Failure? failure})> updateOrder(
      OrderEntity order) async {
    try {
      final model = OrderModel.fromEntity(order);
      await _local.cacheOrder(model);
      if (await _network.isConnected) {
        await _remote.updateOrder(model);
      }
      return (data: order, failure: null);
    } on ServerException catch (e) {
      return (data: null, failure: ServerFailure(message: e.message));
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Failure?> deleteOrder(String orderId) async {
    try {
      await _local.deleteOrderFromCache(orderId);
      if (await _network.isConnected) {
        await _remote.deleteOrder(orderId);
      }
      return null;
    } on ServerException catch (e) {
      return ServerFailure(message: e.message);
    } catch (e) {
      return UnknownFailure(message: e.toString());
    }
  }

  @override
  Stream<List<OrderEntity>> watchOrders(String userId) {
    return _remote
        .watchOrders(userId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<Failure?> updatePaymentStatus(
    String orderId,
    PaymentStatus status, {
    String? pixId,
  }) async {
    try {
      // Atualiza cache local imediatamente para persistir entre reinicializações
      final cached = await _local.getCachedOrders();
      final existing = cached.where((m) => m.id == orderId).firstOrNull;
      if (existing != null) {
        await _local.cacheOrder(OrderModel(
          id: existing.id,
          userId: existing.userId,
          customerName: existing.customerName,
          quantity: existing.quantity,
          unitPrice: existing.unitPrice,
          totalPrice: existing.totalPrice,
          paymentMethod: existing.paymentMethod,
          paymentStatus: status.name,
          notes: existing.notes,
          createdAt: existing.createdAt,
          updatedAt: DateTime.now(),
          pixPaymentId: pixId ?? existing.pixPaymentId,
        ));
      }

      if (await _network.isConnected) {
        await _remote.updatePaymentStatus(orderId, status.name, pixId: pixId);
      }
      return null;
    } on ServerException catch (e) {
      return ServerFailure(message: e.message);
    } catch (e) {
      return UnknownFailure(message: e.toString());
    }
  }
}
