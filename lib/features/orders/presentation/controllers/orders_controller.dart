import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/network_info.dart';
import '../../data/datasources/orders_local_datasource.dart';
import '../../data/datasources/orders_remote_datasource.dart';
import '../../data/repositories/orders_repository_impl.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/orders_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../../stock/presentation/controllers/stock_controller.dart';

class OrdersController extends AsyncNotifier<List<OrderEntity>> {
  late OrdersRepository _repository;

  @override
  Future<List<OrderEntity>> build() async {
    _repository = ref.read(ordersRepositoryProvider);
    final user = ref.watch(currentUserProvider);
    if (user == null) return [];

    final result = await _repository.getOrders(user.id);
    return result.data ?? [];
  }

  Future<String?> createOrder({
    required String customerName,
    required int quantity,
    required PaymentMethod paymentMethod,
    String? notes,
    double? customPrice,
    List<OrderStockItem>? stockItems,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return 'Usuário não autenticado';

    final double resolvedPrice =
        customPrice ?? ref.read(brigadeiroPriceProvider);
    final order = OrderEntity(
      id: '',
      userId: user.id,
      customerName: customerName,
      quantity: quantity,
      unitPrice: resolvedPrice,
      totalPrice: quantity.toDouble() * resolvedPrice,
      paymentMethod: paymentMethod,
      paymentStatus: PaymentStatus.pending,
      notes: notes,
      createdAt: DateTime.now(),
      stockItems: stockItems,
    );

    final result = await _repository.createOrder(order);
    if (result.failure != null) return result.failure!.message;

    final current = state.valueOrNull ?? [];
    state = AsyncData([result.data!, ...current]);

    // Subtract sold quantities from active stock session
    if (stockItems != null && stockItems.isNotEmpty) {
      final session = ref.read(stockSessionProvider).valueOrNull;
      if (session != null && session.isActive && session.isToday) {
        final notifier = ref.read(stockSessionProvider.notifier);
        for (final item in stockItems) {
          final idx = session.entries
              .indexWhere((e) => e.productId == item.productId);
          if (idx >= 0) {
            final entry = session.entries[idx];
            final newQty =
                (entry.currentQuantity - item.quantity).clamp(0, 9999);
            await notifier.updateEntryQuantity(entry.id, newQty);
          }
        }
      }
    }

    return null;
  }

  Future<String?> updateOrder(OrderEntity order) async {
    final result = await _repository.updateOrder(
      order.copyWith(updatedAt: DateTime.now()),
    );
    if (result.failure != null) return result.failure!.message;

    final current = state.valueOrNull ?? [];
    state = AsyncData(
      current.map((o) => o.id == order.id ? result.data! : o).toList(),
    );
    return null;
  }

  Future<String?> deleteOrder(String orderId) async {
    final failure = await _repository.deleteOrder(orderId);
    if (failure != null) return failure.message;

    final current = state.valueOrNull ?? [];
    state = AsyncData(current.where((o) => o.id != orderId).toList());
    return null;
  }

  Future<String?> markAsPaid(String orderId, {String? pixId}) async {
    final failure = await _repository.updatePaymentStatus(
      orderId,
      PaymentStatus.paid,
      pixId: pixId,
    );
    if (failure != null) return failure.message;

    final current = state.valueOrNull ?? [];
    state = AsyncData(
      current
          .map((o) => o.id == orderId
              ? o.copyWith(paymentStatus: PaymentStatus.paid, pixPaymentId: pixId)
              : o)
          .toList(),
    );
    return null;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }
}

final ordersRemoteDatasourceProvider = Provider<OrdersRemoteDatasource>((ref) {
  return OrdersRemoteDatasourceImpl();
});

final ordersLocalDatasourceProvider = Provider<OrdersLocalDatasource>((ref) {
  return OrdersLocalDatasourceImpl();
});

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepositoryImpl(
    remote: ref.read(ordersRemoteDatasourceProvider),
    local: ref.read(ordersLocalDatasourceProvider),
    network: ref.read(networkInfoProvider),
  );
});

final ordersControllerProvider =
    AsyncNotifierProvider<OrdersController, List<OrderEntity>>(() {
  return OrdersController();
});

final todayOrdersProvider = Provider<List<OrderEntity>>((ref) {
  final orders = ref.watch(ordersControllerProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return orders.where((o) {
    final d = o.createdAt;
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }).toList();
});
