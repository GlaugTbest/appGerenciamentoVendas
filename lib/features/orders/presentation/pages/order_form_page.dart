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
import '../../../stock/domain/entities/stock_entry_entity.dart';
import '../../../stock/domain/entities/stock_session_entity.dart';
import '../../../stock/presentation/controllers/stock_controller.dart';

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

  // Stock integration
  final Map<String, int> _stockPicks = {}; // productId → qty
  bool get _usingStock => _stockPicks.isNotEmpty;

  bool get _isEditing => widget.editingOrder != null;

  @override
  void initState() {
    super.initState();
    final order = widget.editingOrder;
    final defaultPrice = ref.read(brigadeiroPriceProvider);

    _nameCtrl = TextEditingController(text: order?.customerName ?? '');
    _qtyCtrl = TextEditingController(
        text: order?.quantity.toString() ?? '');
    _priceCtrl = TextEditingController(
        text: order?.unitPrice.toStringAsFixed(2) ??
            defaultPrice.toStringAsFixed(2));
    _notesCtrl = TextEditingController(text: order?.notes ?? '');
    _paymentMethod = order?.paymentMethod ?? PaymentMethod.pix;
    _paymentStatus = order?.paymentStatus ?? PaymentStatus.pending;

    // Pre-fill stock picks from existing order
    if (order?.stockItems != null) {
      for (final item in order!.stockItems!) {
        _stockPicks[item.productId] = item.quantity;
      }
    }

    _updateTotal();
  }

  void _updateTotal() {
    final qty = int.tryParse(_qtyCtrl.text) ?? 0;
    final price =
        double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0.0;
    setState(() => _total = qty * price);
  }

  void _onStockPickChanged(String productId, int qty) {
    setState(() {
      if (qty <= 0) {
        _stockPicks.remove(productId);
      } else {
        _stockPicks[productId] = qty;
      }
      // Auto-sync quantity field with total from stock
      if (_usingStock) {
        final total =
            _stockPicks.values.fold(0, (s, q) => s + q);
        _qtyCtrl.text = total.toString();
      }
      _updateTotal();
    });
  }

  void _toggleStockProduct(StockEntryEntity entry, bool selected) {
    setState(() {
      if (selected) {
        _stockPicks[entry.productId] = 1;
      } else {
        _stockPicks.remove(entry.productId);
      }
      if (_usingStock) {
        final total =
            _stockPicks.values.fold(0, (s, q) => s + q);
        _qtyCtrl.text = total.toString();
      }
      _updateTotal();
    });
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

    // Build stock items from picks
    List<OrderStockItem>? stockItems;
    if (_usingStock && !_isEditing) {
      final session =
          ref.read(stockSessionProvider).valueOrNull;
      if (session != null) {
        stockItems = _stockPicks.entries.map((e) {
          final entry = session.entries.firstWhere(
            (en) => en.productId == e.key,
            orElse: () => StockEntryEntity(
              id: '',
              productId: e.key,
              productName: e.key,
              emoji: '📦',
              initialQuantity: 0,
              currentQuantity: 0,
            ),
          );
          return OrderStockItem(
            productId: e.key,
            productName: entry.productName,
            emoji: entry.emoji,
            quantity: e.value,
          );
        }).toList();
      }
    }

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
            stockItems: stockItems,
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
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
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
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final stockSession =
        ref.watch(stockSessionProvider).valueOrNull;
    final hasActiveStock = stockSession != null &&
        stockSession.isActive &&
        stockSession.isToday &&
        stockSession.entries.isNotEmpty;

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

            // Stock picker (shown only when session active and creating)
            if (hasActiveStock && !_isEditing) ...[
              _StockPickerSection(
                session: stockSession!,
                picks: _stockPicks,
                onToggle: _toggleStockProduct,
                onQtyChanged: _onStockPickChanged,
              ),
              const SizedBox(height: 16),
            ],

            // Existing orders: show stock items summary (read-only)
            if (_isEditing &&
                widget.editingOrder?.stockItems != null &&
                widget.editingOrder!.stockItems!.isNotEmpty) ...[
              _StockItemsSummary(
                  items: widget.editingOrder!.stockItems!),
              const SizedBox(height: 16),
            ],

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: _usingStock && !_isEditing
                        ? 'Qtd. total (estoque)'
                        : 'Quantidade',
                    controller: _qtyCtrl,
                    validator: (v) => AppValidators.positiveInt(v),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    onChanged: _usingStock && !_isEditing
                        ? null
                        : (_) => _updateTotal(),
                    textInputAction: TextInputAction.next,
                    readOnly: _usingStock && !_isEditing,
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
                color: AppColors.primary.withValues(alpha: 0.06),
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
              label: _isEditing
                  ? 'Salvar alterações'
                  : 'Registrar pedido',
              onPressed: _save,
              isLoading: _isLoading,
              icon: _isEditing
                  ? Icons.save_rounded
                  : Icons.check_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Stock picker section
// ────────────────────────────────────────────────────────────────────────────

class _StockPickerSection extends StatelessWidget {
  final StockSessionEntity session;
  final Map<String, int> picks;
  final void Function(StockEntryEntity entry, bool selected) onToggle;
  final void Function(String productId, int qty) onQtyChanged;

  const _StockPickerSection({
    required this.session,
    required this.picks,
    required this.onToggle,
    required this.onQtyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                const Icon(Icons.inventory_2_outlined,
                    size: 16, color: AppColors.secondary),
                const SizedBox(width: 6),
                Text(
                  'Descontar do estoque',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondary,
                      ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'opcional',
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: 'Poppins',
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...session.entries.map((entry) {
            final isSelected = picks.containsKey(entry.productId);
            final qty = picks[entry.productId] ?? 1;
            final available = entry.currentQuantity;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.04)
                    : Colors.transparent,
              ),
              child: Column(
                children: [
                  InkWell(
                    onTap: available > 0
                        ? () => onToggle(entry, !isSelected)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Text(entry.emoji,
                              style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.productName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                ),
                                Text(
                                  available > 0
                                      ? '$available und. disponíveis'
                                      : 'Esgotado',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontFamily: 'Poppins',
                                    color: available > 0
                                        ? (entry.isLow
                                            ? AppColors.warning
                                            : AppColors.textSecondary)
                                        : AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (available == 0)
                            const Icon(Icons.block_rounded,
                                size: 18, color: AppColors.textHint)
                          else
                            AnimatedSwitcher(
                              duration:
                                  const Duration(milliseconds: 150),
                              child: Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                key: ValueKey(isSelected),
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textHint,
                                size: 22,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  // Quantity stepper (visible when selected)
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: isSelected
                        ? Padding(
                            padding: const EdgeInsets.fromLTRB(
                                14, 0, 14, 10),
                            child: Row(
                              children: [
                                Text(
                                  'Quantidade vendida:',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: AppColors.textSecondary),
                                ),
                                const Spacer(),
                                _StockQtyStepper(
                                  value: qty,
                                  max: available,
                                  onChanged: (v) => onQtyChanged(
                                      entry.productId, v),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  if (entry != session.entries.last)
                    const Divider(height: 1, indent: 14),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Stock quantity stepper (inside order form)
// ────────────────────────────────────────────────────────────────────────────

class _StockQtyStepper extends StatefulWidget {
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  const _StockQtyStepper({
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  State<_StockQtyStepper> createState() => _StockQtyStepperState();
}

class _StockQtyStepperState extends State<_StockQtyStepper> {
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value.toString());
  }

  @override
  void didUpdateWidget(_StockQtyStepper old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      final t = widget.value.toString();
      if (_ctrl.text != t) _ctrl.text = t;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _commit() {
    final v = int.tryParse(_ctrl.text);
    if (v != null && v > 0) {
      widget.onChanged(v.clamp(1, widget.max));
    } else {
      _ctrl.text = widget.value.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MiniBtn(
          icon: Icons.remove,
          enabled: widget.value > 1,
          onTap: () => widget.onChanged(widget.value - 1),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 52,
          child: TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                  vertical: 6, horizontal: 4),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: AppColors.primary),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.4)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                    color: AppColors.primary, width: 1.5),
              ),
            ),
            onSubmitted: (_) => _commit(),
            onTapOutside: (_) {
              FocusScope.of(context).unfocus();
              _commit();
            },
          ),
        ),
        const SizedBox(width: 4),
        _MiniBtn(
          icon: Icons.add,
          enabled: widget.value < widget.max,
          onTap: () => widget.onChanged(widget.value + 1),
        ),
      ],
    );
  }
}

class _MiniBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _MiniBtn(
      {required this.icon,
      required this.enabled,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.divider,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon,
            size: 16,
            color: enabled ? AppColors.primary : AppColors.textHint),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Read-only summary of stock items (edit mode)
// ────────────────────────────────────────────────────────────────────────────

class _StockItemsSummary extends StatelessWidget {
  final List<OrderStockItem> items;
  const _StockItemsSummary({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined,
                  size: 14, color: AppColors.secondary),
              const SizedBox(width: 6),
              Text(
                'Produtos descontados do estoque',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Text(item.emoji,
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(item.productName,
                          style:
                              Theme.of(context).textTheme.bodySmall)),
                  Text(
                    '${item.quantity} und.',
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
