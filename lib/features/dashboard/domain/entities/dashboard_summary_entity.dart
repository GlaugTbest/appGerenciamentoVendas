class DashboardSummaryEntity {
  final double totalSalesToday;
  final double totalSalesMonth;
  final int totalQuantityToday;
  final int totalQuantityMonth;
  final double totalExpensesMonth;
  final double estimatedProfitMonth;
  final double averageTicket;
  final List<DailySalesPoint> weeklyChart;

  const DashboardSummaryEntity({
    required this.totalSalesToday,
    required this.totalSalesMonth,
    required this.totalQuantityToday,
    required this.totalQuantityMonth,
    required this.totalExpensesMonth,
    required this.estimatedProfitMonth,
    required this.averageTicket,
    required this.weeklyChart,
  });

  static DashboardSummaryEntity empty() => const DashboardSummaryEntity(
        totalSalesToday: 0,
        totalSalesMonth: 0,
        totalQuantityToday: 0,
        totalQuantityMonth: 0,
        totalExpensesMonth: 0,
        estimatedProfitMonth: 0,
        averageTicket: 0,
        weeklyChart: [],
      );
}

class DailySalesPoint {
  final DateTime date;
  final double total;
  final int quantity;

  const DailySalesPoint({
    required this.date,
    required this.total,
    required this.quantity,
  });
}
