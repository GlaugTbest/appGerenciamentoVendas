import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/entities/expense_entity.dart';
import '../controllers/expenses_controller.dart';

class ExpenseFormPage extends ConsumerStatefulWidget {
  final ExpenseEntity? editingExpense;
  const ExpenseFormPage({super.key, this.editingExpense});

  @override
  ConsumerState<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends ConsumerState<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _notesCtrl;
  late ExpenseCategory _category;
  late DateTime _purchaseDate;
  bool _isLoading = false;
  double _total = 0;

  bool get _isEditing => widget.editingExpense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.editingExpense;
    _nameCtrl = TextEditingController(text: e?.productName ?? '');
    _qtyCtrl = TextEditingController(
        text: e?.quantity.toString() ?? '');
    _priceCtrl = TextEditingController(
        text: e?.unitPrice.toStringAsFixed(2) ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _category = e?.category ?? ExpenseCategory.ingredients;
    _purchaseDate = e?.purchaseDate ?? DateTime.now();
    _updateTotal();
  }

  void _updateTotal() {
    final qty =
        double.tryParse(_qtyCtrl.text.replaceAll(',', '.')) ?? 0;
    final price =
        double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0.0;
    setState(() => _total = qty * price);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _purchaseDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final qty =
        double.parse(_qtyCtrl.text.replaceAll(',', '.'));
    final price =
        double.parse(_priceCtrl.text.replaceAll(',', '.'));

    String? error;
    if (_isEditing) {
      error = await ref
          .read(expensesControllerProvider.notifier)
          .updateExpense(widget.editingExpense!.copyWith(
            productName: _nameCtrl.text.trim(),
            quantity: qty,
            unitPrice: price,
            totalPrice: qty * price,
            category: _category,
            purchaseDate: _purchaseDate,
            notes: _notesCtrl.text.trim().isEmpty
                ? null
                : _notesCtrl.text.trim(),
          ));
    } else {
      error = await ref
          .read(expensesControllerProvider.notifier)
          .createExpense(
            productName: _nameCtrl.text.trim(),
            quantity: qty,
            unitPrice: price,
            category: _category,
            purchaseDate: _purchaseDate,
            notes: _notesCtrl.text.trim().isEmpty
                ? null
                : _notesCtrl.text.trim(),
          );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
        ),
      );
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Gasto' : 'Novo Gasto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              label: 'Nome do produto',
              controller: _nameCtrl,
              validator: (v) => AppValidators.required(v, 'Nome'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Quantidade',
                    controller: _qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    validator: (v) => AppValidators.positiveDouble(
                        v, 'Quantidade'),
                    onChanged: (_) => _updateTotal(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Valor unitário (R\$)',
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    validator: (v) => AppValidators.positiveDouble(v),
                    onChanged: (_) => _updateTotal(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha:0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total do item',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    AppFormatters.currency(_total),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Categoria',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ExpenseCategory.values.map((cat) {
                final selected = _category == cat;
                return ChoiceChip(
                  label: Text('${cat.emoji} ${cat.label}'),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = cat),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : null,
                    fontFamily: 'Poppins',
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Data da compra'),
              subtitle: Text(AppFormatters.date(_purchaseDate)),
              trailing: const Icon(Icons.calendar_today_rounded,
                  color: AppColors.primary),
              onTap: _pickDate,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Observações (opcional)',
              controller: _notesCtrl,
              maxLines: 2,
            ),
            const SizedBox(height: 28),
            AppButton(
              label: _isEditing ? 'Salvar alterações' : 'Registrar gasto',
              onPressed: _save,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
