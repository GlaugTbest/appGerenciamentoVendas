import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/entities/order_entity.dart';
import '../controllers/orders_controller.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';

class OrderFormPage extends ConsumerStatefulWidget {
  final OrderEntity? editingOrder;

  const OrderFormPage({super.key, this.editingOrder});

  @override
  ConsumerState<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends ConsumerState<OrderFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _notesCtrl;
  late PaymentMethod _paymentMethod;
  late PaymentStatus _paymentStatus;
  bool _isLoading = false;
  double _total = 0;

  bool get _isEditing => widget.editingOrder != null;

  @override
  void initState() {
    super.initState();
    final order = widget.editingOrder;
    final defaultPrice =
        ref.read(brigadeiroPriceProvider);

    _nameCtrl = TextEditingController(text: order?.customerName ?? '');
    _qtyCtrl = TextEditingController(
        text: order?.quantity.toString() ?? '');
    _priceCtrl = TextEditingController(
        text: order?.unitPrice.toStringAsFixed(2) ??
            defaultPrice.toStringAsFixed(2));
    _notesCtrl = TextEditingController(text: order?.notes ?? '');
    _paymentMethod = order?.paymentMethod ?? PaymentMethod.pix;
    _paymentStatus = order?.paymentStatus ?? PaymentStatus.pending;
    _updateTotal();
  }

  void _updateTotal() {
    final qty = int.tryParse(_qtyCtrl.text) ?? 0;
    final price = double.tryParse(
            _priceCtrl.text.replaceAll(',', '.')) ??
        0.0;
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final qty = int.parse(_qtyCtrl.text);
    final price = double.parse(_priceCtrl.text.replaceAll(',', '.'));

    String? error;
    if (_isEditing) {
      error = await ref.read(ordersControllerProvider.notifier).updateOrder(
            widget.editingOrder!.copyWith(
              customerName: _nameCtrl.text.trim(),
              quantity: qty,
              unitPrice: price,
              totalPrice: qty * price,
              paymentMethod: _paymentMethod,
              paymentStatus: _paymentStatus,
              notes: _notesCtrl.text.trim().isEmpty
                  ? null
                  : _notesCtrl.text.trim(),
              updatedAt: DateTime.now(),
            ),
          );
    } else {
      error = await ref.read(ordersControllerProvider.notifier).createOrder(
            customerName: _nameCtrl.text.trim(),
            quantity: qty,
            paymentMethod: _paymentMethod,
            notes: _notesCtrl.text.trim().isEmpty
                ? null
                : _notesCtrl.text.trim(),
            customPrice: price,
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
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _isEditing ? 'Pedido atualizado!' : 'Pedido registrado!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Pedido' : 'Novo Pedido'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              label: 'Nome do cliente',
              controller: _nameCtrl,
              validator: (v) => AppValidators.required(v, 'Nome'),
              textInputAction: TextInputAction.next,
              prefixIcon:
                  const Icon(Icons.person_outline_rounded, size: 20),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Quantidade',
                    controller: _qtyCtrl,
                    validator: (v) => AppValidators.positiveInt(v),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    onChanged: (_) => _updateTotal(),
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: 'Valor unitário (R\$)',
                    controller: _priceCtrl,
                    validator: (v) => AppValidators.positiveDouble(v),
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[\d,.]'))
                    ],
                    onChanged: (_) => _updateTotal(),
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha:0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    AppFormatters.currency(_total),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Forma de pagamento',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: PaymentMethod.values.map((method) {
                final selected = _paymentMethod == method;
                return ChoiceChip(
                  label: Text(method.label),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _paymentMethod = method),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : null,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Status do pagamento',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: PaymentStatus.values.map((status) {
                final selected = _paymentStatus == status;
                return ChoiceChip(
                  label: Text(status.label),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _paymentStatus = status),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : null,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Observações (opcional)',
              controller: _notesCtrl,
              maxLines: 3,
              prefixIcon: const Icon(Icons.notes_rounded, size: 20),
            ),
            const SizedBox(height: 28),
            AppButton(
              label: _isEditing ? 'Salvar alterações' : 'Registrar pedido',
              onPressed: _save,
              isLoading: _isLoading,
              icon: _isEditing ? Icons.save_rounded : Icons.check_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
