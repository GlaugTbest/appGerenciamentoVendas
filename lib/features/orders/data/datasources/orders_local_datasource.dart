import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/order_model.dart';

abstract class OrdersLocalDatasource {
  Future<void> cacheOrders(List<OrderModel> orders);
  Future<List<OrderModel>> getCachedOrders();
  Future<void> cacheOrder(OrderModel order);
  Future<void> deleteOrderFromCache(String id);
}

class OrdersLocalDatasourceImpl implements OrdersLocalDatasource {
  Box<OrderModel> get _box => Hive.box<OrderModel>(AppConstants.ordersBox);

  @override
  Future<void> cacheOrders(List<OrderModel> orders) async {
    try {
      await _box.clear();
      final map = {for (final o in orders) o.id: o};
      await _box.putAll(map);
    } catch (e) {
      throw CacheException(message: 'Erro ao salvar pedidos localmente');
    }
  }

  @override
  Future<List<OrderModel>> getCachedOrders() async {
    try {
      return _box.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      throw CacheException(message: 'Erro ao ler pedidos do cache');
    }
  }

  @override
  Future<void> cacheOrder(OrderModel order) async {
    try {
      await _box.put(order.id, order);
    } catch (e) {
      throw CacheException(message: 'Erro ao salvar pedido localmente');
    }
  }

  @override
  Future<void> deleteOrderFromCache(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw CacheException(message: 'Erro ao excluir pedido do cache');
    }
  }
}
