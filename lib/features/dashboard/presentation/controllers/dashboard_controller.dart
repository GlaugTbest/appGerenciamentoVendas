import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/dashboard_summary_entity.dart';
import '../../../orders/presentation/controllers/orders_controller.dart';
import '../../../expenses/presentation/controllers/expenses_controller.dart';
import '../../../orders/domain/entities/order_entity.dart';

final dashboardSummaryProvider = Provider<DashboardSummaryEntity>((ref) {
  final orders = ref.watch(ordersControllerProvider).valueOrNull ?? [];
  final expenses = ref.watch(expensesControllerProvider).valueOrNull ?? [];

  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final startOfDay = DateTime(now.year, now.month, now.day);

  final paidOrders = orders.where((o) => o.paymentStatus == PaymentStatus.paid);

  final todayOrders = paidOrders
      .where((o) => o.createdAt.isAfter(startOfDay))
      .toList();

  final monthOrders = paidOrders
      .where((o) => o.createdAt.isAfter(startOfMonth))
      .toList();

  final totalSalesToday = todayOrders.fold(0.0, (s, o) => s + o.totalPrice);
  final totalSalesMonth = monthOrders.fold(0.0, (s, o) => s + o.totalPrice);
  final totalQtyToday = todayOrders.fold(0, (s, o) => s + o.quantity);
  final totalQtyMonth = monthOrders.fold(0, (s, o) => s + o.quantity);

  final monthExpenses = expenses
      .where((e) =>
          e.purchaseDate.year == now.year && e.purchaseDate.month == now.month)
      .fold(0.0, (s, e) => s + e.totalPrice);

  final profit = totalSalesMonth - monthExpenses;
  final avgTicket =
      monthOrders.isEmpty ? 0.0 : totalSalesMonth / monthOrders.length;

  // Weekly chart (last 7 days)
  final weeklyChart = List.generate(7, (i) {
    final day = now.subtract(Duration(days: 6 - i));
    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final dayOrders = paidOrders
        .where((o) =>
            o.createdAt.isAfter(dayStart) && o.createdAt.isBefore(dayEnd))
        .toList();
    return DailySalesPoint(
      date: dayStart,
      total: dayOrders.fold(0.0, (s, o) => s + o.totalPrice),
      quantity: dayOrders.fold(0, (s, o) => s + o.quantity),
    );
  });

  return DashboardSummaryEntity(
    totalSalesToday: totalSalesToday,
    totalSalesMonth: totalSalesMonth,
    totalQuantityToday: totalQtyToday,
    totalQuantityMonth: totalQtyMonth,
    totalExpensesMonth: monthExpenses,
    estimatedProfitMonth: profit,
    averageTicket: avgTicket,
    weeklyChart: weeklyChart,
  );
});
