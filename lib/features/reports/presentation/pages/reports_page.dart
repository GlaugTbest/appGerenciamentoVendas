import 'dart:io';
import 'package:excel/excel.dart' hide Border;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../orders/domain/entities/order_entity.dart';
import '../../../orders/presentation/controllers/orders_controller.dart';
import '../../../expenses/presentation/controllers/expenses_controller.dart';
import '../../../expenses/domain/entities/expense_entity.dart';

enum ReportPeriod { day, week, month }

extension ReportPeriodExt on ReportPeriod {
  String get label {
    switch (this) {
      case ReportPeriod.day: return 'Hoje';
      case ReportPeriod.week: return 'Esta semana';
      case ReportPeriod.month: return 'Este mês';
    }
  }
}

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  ReportPeriod _period = ReportPeriod.month;
  bool _isExporting = false;

  List<OrderEntity> _filteredOrders(List<OrderEntity> all) {
    final now = DateTime.now();
    DateTime from;
    switch (_period) {
      case ReportPeriod.day:
        from = DateTime(now.year, now.month, now.day);
        break;
      case ReportPeriod.week:
        from = now.subtract(Duration(days: now.weekday - 1));
        from = DateTime(from.year, from.month, from.day);
        break;
      case ReportPeriod.month:
        from = DateTime(now.year, now.month, 1);
        break;
    }
    return all
        .where((o) => o.createdAt.isAfter(from))
        .where((o) => o.paymentStatus == PaymentStatus.paid)
        .toList();
  }

  List<ExpenseEntity> _filteredExpenses(List<ExpenseEntity> all) {
    final now = DateTime.now();
    DateTime from;
    switch (_period) {
      case ReportPeriod.day:
        from = DateTime(now.year, now.month, now.day);
        break;
      case ReportPeriod.week:
        from = now.subtract(Duration(days: now.weekday - 1));
        from = DateTime(from.year, from.month, from.day);
        break;
      case ReportPeriod.month:
        from = DateTime(now.year, now.month, 1);
        break;
    }
    return all.where((e) => e.purchaseDate.isAfter(from)).toList();
  }

  Future<void> _exportPDF(
      List<OrderEntity> orders, List<ExpenseEntity> expenses) async {
    setState(() => _isExporting = true);
    try {
      final pdf = pw.Document();
      final totalSales = orders.fold(0.0, (s, o) => s + o.totalPrice);
      final totalExpenses = expenses.fold(0.0, (s, e) => s + e.totalPrice);
      final profit = totalSales - totalExpenses;

      pdf.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Relatório de Vendas — ${_period.label}',
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Text(
              'Gerado em: ${AppFormatters.dateTime(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 20),
          // Summary
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Resumo Financeiro',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Total de vendas:'),
                      pw.Text(AppFormatters.currency(totalSales)),
                    ]),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Total de gastos:'),
                      pw.Text(AppFormatters.currency(totalExpenses)),
                    ]),
                pw.Divider(),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Lucro estimado:',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(AppFormatters.currency(profit),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ]),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          if (orders.isNotEmpty) ...[
            pw.Text('Pedidos (${orders.length})',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headers: ['Cliente', 'Qtd', 'Valor', 'Pagamento', 'Data'],
              data: orders.map((o) => [
                    o.customerName,
                    o.quantity.toString(),
                    AppFormatters.currency(o.totalPrice),
                    o.paymentMethod.label,
                    AppFormatters.date(o.createdAt),
                  ]).toList(),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.grey200),
            ),
          ],
          if (expenses.isNotEmpty) ...[
            pw.SizedBox(height: 20),
            pw.Text('Gastos de Producao (${expenses.length})',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headers: ['Produto', 'Qtd', 'Unit.', 'Total', 'Categoria'],
              data: expenses.map((e) => [
                    e.productName,
                    e.quantity.toString(),
                    AppFormatters.currency(e.unitPrice),
                    AppFormatters.currency(e.totalPrice),
                    e.category.label,
                  ]).toList(),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.grey200),
            ),
          ],
        ],
      ));

      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/relatorio_${_period.name}_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Relatório ${_period.label} — Doce Controle',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao gerar PDF: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportExcel(
      List<OrderEntity> orders, List<ExpenseEntity> expenses) async {
    setState(() => _isExporting = true);
    try {
      final excel = Excel.createExcel();

      // Orders sheet
      final ordersSheet = excel['Pedidos'];
      ordersSheet.appendRow([
        TextCellValue('Cliente'),
        TextCellValue('Quantidade'),
        TextCellValue('Valor Unitário'),
        TextCellValue('Total'),
        TextCellValue('Pagamento'),
        TextCellValue('Status'),
        TextCellValue('Data'),
      ]);
      for (final o in orders) {
        ordersSheet.appendRow([
          TextCellValue(o.customerName),
          IntCellValue(o.quantity),
          DoubleCellValue(o.unitPrice),
          DoubleCellValue(o.totalPrice),
          TextCellValue(o.paymentMethod.label),
          TextCellValue(o.paymentStatus.label),
          TextCellValue(AppFormatters.date(o.createdAt)),
        ]);
      }

      // Expenses sheet
      final expSheet = excel['Gastos'];
      expSheet.appendRow([
        TextCellValue('Produto'),
        TextCellValue('Quantidade'),
        TextCellValue('Valor Unitário'),
        TextCellValue('Total'),
        TextCellValue('Categoria'),
        TextCellValue('Data'),
      ]);
      for (final e in expenses) {
        expSheet.appendRow([
          TextCellValue(e.productName),
          DoubleCellValue(e.quantity),
          DoubleCellValue(e.unitPrice),
          DoubleCellValue(e.totalPrice),
          TextCellValue(e.category.label),
          TextCellValue(AppFormatters.date(e.purchaseDate)),
        ]);
      }

      // Summary sheet
      final sumSheet = excel['Resumo'];
      final totalSales = orders.fold(0.0, (s, o) => s + o.totalPrice);
      final totalExp = expenses.fold(0.0, (s, e) => s + e.totalPrice);
      sumSheet.appendRow([TextCellValue('Período'), TextCellValue(_period.label)]);
      sumSheet.appendRow([TextCellValue('Total vendas'), DoubleCellValue(totalSales)]);
      sumSheet.appendRow([TextCellValue('Total gastos'), DoubleCellValue(totalExp)]);
      sumSheet.appendRow([TextCellValue('Lucro estimado'), DoubleCellValue(totalSales - totalExp)]);
      sumSheet.appendRow([TextCellValue('Qtd pedidos'), IntCellValue(orders.length)]);

      // Remove default sheet
      excel.delete('Sheet1');

      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/relatorio_${_period.name}_${DateTime.now().millisecondsSinceEpoch}.xlsx');
      await file.writeAsBytes(excel.encode()!);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Planilha ${_period.label} — Doce Controle',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao gerar planilha: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = _filteredOrders(
        ref.watch(ordersControllerProvider).valueOrNull ?? []);
    final expenses = _filteredExpenses(
        ref.watch(expensesControllerProvider).valueOrNull ?? []);

    final totalSales = orders.fold(0.0, (s, o) => s + o.totalPrice);
    final totalExp = expenses.fold(0.0, (s, e) => s + e.totalPrice);
    final profit = totalSales - totalExp;

    return Scaffold(
      appBar: AppBar(title: const Text('Relatórios')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Period selector
          Row(
            children: ReportPeriod.values.map((p) {
              final selected = _period == p;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(p.label,
                        style: const TextStyle(fontSize: 13)),
                    selected: selected,
                    onSelected: (_) => setState(() => _period = p),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : null,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          // Summary cards
          _SummaryRow(
            label: 'Total Vendas',
            value: AppFormatters.currency(totalSales),
            icon: Icons.trending_up_rounded,
            color: AppColors.cardSales,
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Total Gastos',
            value: AppFormatters.currency(totalExp),
            icon: Icons.shopping_cart_outlined,
            color: AppColors.cardExpenses,
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Lucro Estimado',
            value: AppFormatters.currency(profit),
            icon: Icons.savings_rounded,
            color: profit >= 0 ? AppColors.cardProfit : AppColors.error,
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Pedidos pagos',
            value: '${orders.length} pedidos • ${orders.fold(0, (s, o) => s + o.quantity)} und.',
            icon: Icons.receipt_long_rounded,
            color: AppColors.cardAverage,
          ),
          const SizedBox(height: 28),
          Text('Exportar relatório',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed:
                _isExporting ? null : () => _exportPDF(orders, expenses),
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: const Text('Exportar como PDF'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _isExporting
                ? null
                : () => _exportExcel(orders, expenses),
            icon: const Icon(Icons.table_chart_rounded),
            label: const Text('Exportar como Planilha (XLSX)'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              backgroundColor: AppColors.success,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
          if (_isExporting) ...[
            const SizedBox(height: 16),
            const Center(
              child: Column(
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 8),
                  Text('Gerando arquivo...'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha:0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha:0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
