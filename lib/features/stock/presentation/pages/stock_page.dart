import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/stock_entry_entity.dart';
import '../../domain/entities/stock_product_entity.dart';
import '../../domain/entities/stock_session_entity.dart';
import '../controllers/stock_controller.dart';

// ────────────────────────────────────────────────────────────────────────────
// Page
// ────────────────────────────────────────────────────────────────────────────

class StockPage extends ConsumerWidget {
  const StockPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(stockSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estoque'),
        actions: [
          sessionAsync.when(
            data: (session) {
              if (session != null && session.isActive && session.isToday) {
                return PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'add') {
                      _openAddProductSheet(context, ref, session);
                    } else if (value == 'close') {
                      _confirmCloseDay(context, ref);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'add',
                      child: Row(
                        children: [
                          Icon(Icons.add_circle_outline, size: 18),
                          SizedBox(width: 8),
                          Text('Adicionar produto'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'close',
                      child: Row(
                        children: [
                          Icon(Icons.lock_outline, size: 18,
                              color: AppColors.error),
                          SizedBox(width: 8),
                          Text('Encerrar dia',
                              style: TextStyle(color: AppColors.error)),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: sessionAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Text('Erro ao carregar estoque: $e'),
        ),
        data: (session) {
          if (session == null || !session.isToday) {
            return _NoSessionView(lastSession: ref.watch(lastSessionProvider));
          }
          if (!session.isActive) {
            return _ClosedSessionView(session: session);
          }
          return _ActiveSessionView(session: session);
        },
      ),
    );
  }

  void _confirmCloseDay(BuildContext context, WidgetRef ref) {
    showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Encerrar dia?'),
        content: const Text(
          'O estoque de hoje será fechado. Você poderá ver o resumo mas não poderá mais editar as quantidades.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.of(dialogCtx).pop();
              await ref.read(stockSessionProvider.notifier).closeDay();
            },
            child: const Text('Encerrar'),
          ),
        ],
      ),
    );
  }

  void _openAddProductSheet(
    BuildContext context,
    WidgetRef ref,
    StockSessionEntity session,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddProductToSessionSheet(
        existingProductIds:
            session.entries.map((e) => e.productId).toSet(),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// No-session view (Iniciar Dia CTA)
// ────────────────────────────────────────────────────────────────────────────

class _NoSessionView extends StatelessWidget {
  final StockSessionEntity? lastSession;
  const _NoSessionView({this.lastSession});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Illustration
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    size: 56,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Pronta para começar?',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Inicie seu dia informando quais produtos você tem disponíveis hoje e suas quantidades.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                // Last session preview
                if (lastSession != null && lastSession!.entries.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Produtos do último dia',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...lastSession!.entries.take(4).map(
                        (e) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Row(
                            children: [
                              Text(e.emoji, style: const TextStyle(fontSize: 22)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  e.productName,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              Text(
                                '${e.initialQuantity} und.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                  if (lastSession!.entries.length > 4)
                    Text(
                      '+ ${lastSession!.entries.length - 4} produtos',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                ],
              ],
            ),
          ),
        ),
        // CTA Button
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: () => _openStartDaySheet(context),
                icon: const Icon(Icons.wb_sunny_rounded),
                label: const Text(
                  'Iniciar Dia',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openStartDaySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StartDaySheet(lastSession: lastSession),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Active session view
// ────────────────────────────────────────────────────────────────────────────

class _ActiveSessionView extends ConsumerWidget {
  final StockSessionEntity session;
  const _ActiveSessionView({required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = session.alertCount;

    return Column(
      children: [
        // Alert banner
        if (alerts > 0)
          _AlertBanner(
            lowCount: session.lowStockCount,
            emptyCount: session.emptyCount,
          ),
        // Total bar
        _TotalBar(session: session),
        // Entries list
        Expanded(
          child: session.entries.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum produto no estoque',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  itemCount: session.entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = session.entries[index];
                    return _StockEntryCard(
                      entry: entry,
                      onQuantityChanged: (qty) => ref
                          .read(stockSessionProvider.notifier)
                          .updateEntryQuantity(entry.id, qty),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Closed session view
// ────────────────────────────────────────────────────────────────────────────

class _ClosedSessionView extends StatelessWidget {
  final StockSessionEntity session;
  const _ClosedSessionView({required this.session});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.textSecondary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppColors.textSecondary.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.lock_outline,
                  color: AppColors.textSecondary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Dia encerrado — apenas consulta',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: session.entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final e = session.entries[index];
              return Opacity(
                opacity: 0.6,
                child: _StockEntryCard(
                  entry: e,
                  readOnly: true,
                  onQuantityChanged: (_) {},
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Alert banner
// ────────────────────────────────────────────────────────────────────────────

class _AlertBanner extends StatelessWidget {
  final int lowCount;
  final int emptyCount;
  const _AlertBanner({required this.lowCount, required this.emptyCount});

  @override
  Widget build(BuildContext context) {
    final color = emptyCount > 0 ? AppColors.error : AppColors.warning;
    final lightColor =
        emptyCount > 0 ? AppColors.errorLight : AppColors.warningLight;

    String message;
    if (emptyCount > 0 && lowCount > 0) {
      message =
          '$emptyCount produto(s) esgotado(s) e $lowCount com estoque baixo';
    } else if (emptyCount > 0) {
      message = '$emptyCount produto(s) esgotado(s)';
    } else {
      message = '$lowCount produto(s) com estoque baixo (menos de 10 und.)';
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            emptyCount > 0
                ? Icons.error_outline_rounded
                : Icons.warning_amber_rounded,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Total bar
// ────────────────────────────────────────────────────────────────────────────

class _TotalBar extends StatelessWidget {
  final StockSessionEntity session;
  const _TotalBar({required this.session});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${session.entries.length} produto(s) cadastrado(s)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${session.totalItems} und. total',
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Stock entry card (active)
// ────────────────────────────────────────────────────────────────────────────

class _StockEntryCard extends StatefulWidget {
  final StockEntryEntity entry;
  final ValueChanged<int> onQuantityChanged;
  final bool readOnly;

  const _StockEntryCard({
    required this.entry,
    required this.onQuantityChanged,
    this.readOnly = false,
  });

  @override
  State<_StockEntryCard> createState() => _StockEntryCardState();
}

class _StockEntryCardState extends State<_StockEntryCard> {
  late TextEditingController _ctrl;

  Color get _statusColor {
    if (widget.entry.isEmpty) return AppColors.error;
    if (widget.entry.isLow) return AppColors.warning;
    return AppColors.success;
  }

  Color get _statusLightColor {
    if (widget.entry.isEmpty) return AppColors.errorLight;
    if (widget.entry.isLow) return AppColors.warningLight;
    return AppColors.successLight;
  }

  String get _statusLabel {
    if (widget.entry.isEmpty) return 'Esgotado';
    if (widget.entry.isLow) return 'Baixo';
    return 'OK';
  }

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
        text: widget.entry.currentQuantity.toString());
  }

  @override
  void didUpdateWidget(_StockEntryCard old) {
    super.didUpdateWidget(old);
    if (old.entry.currentQuantity != widget.entry.currentQuantity) {
      final newText = widget.entry.currentQuantity.toString();
      if (_ctrl.text != newText) {
        _ctrl.text = newText;
        _ctrl.selection =
            TextSelection.collapsed(offset: newText.length);
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _commit(String raw) {
    final val = int.tryParse(raw);
    if (val != null && val >= 0) {
      widget.onQuantityChanged(val);
    } else {
      _ctrl.text = widget.entry.currentQuantity.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final color = _statusColor;
    final lightColor = _statusLightColor;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Text(entry.emoji,
                  style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.productName,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Inicial: ${entry.initialQuantity} und.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: lightColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: entry.percentRemaining,
              minHeight: 6,
              backgroundColor: color.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 10),
          // Quantity stepper
          if (!widget.readOnly)
            Row(
              children: [
                Text(
                  'Quantidade atual',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const Spacer(),
                _StepperButton(
                  icon: Icons.remove,
                  onTap: entry.currentQuantity > 0
                      ? () => widget.onQuantityChanged(
                          entry.currentQuantity - 1)
                      : null,
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 60,
                  child: TextField(
                    controller: _ctrl,
                    readOnly: widget.readOnly,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: color,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 4),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                            color: color.withValues(alpha: 0.4)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                            color: color.withValues(alpha: 0.4)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: color, width: 1.5),
                      ),
                    ),
                    onSubmitted: _commit,
                    onTapOutside: (_) {
                      FocusScope.of(context).unfocus();
                      _commit(_ctrl.text);
                    },
                  ),
                ),
                const SizedBox(width: 6),
                _StepperButton(
                  icon: Icons.add,
                  onTap: () =>
                      widget.onQuantityChanged(entry.currentQuantity + 1),
                ),
              ],
            )
          else
            Text(
              'Restante: ${entry.currentQuantity} und.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepperButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: onTap != null
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.divider,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap != null ? AppColors.primary : AppColors.textHint,
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Start Day Bottom Sheet
// ────────────────────────────────────────────────────────────────────────────

class _StartDaySheet extends ConsumerStatefulWidget {
  final StockSessionEntity? lastSession;
  const _StartDaySheet({this.lastSession});

  @override
  ConsumerState<_StartDaySheet> createState() => _StartDaySheetState();
}

class _StartDaySheetState extends ConsumerState<_StartDaySheet> {
  final Map<String, int> _quantities = {};
  final Set<String> _selected = {};
  bool _isLoading = false;
  bool _showNewForm = false;

  // new product form
  final _nameCtrl = TextEditingController();
  String _newEmoji = '📦';

  static const _emojis = [
    '🍫', '🍬', '🎂', '🧁', '🍰', '🍩', '🍪', '🍭',
    '🍡', '🎁', '🍦', '🍧', '🍨', '🍮', '🧇', '🍞',
  ];

  @override
  void initState() {
    super.initState();
    // Pre-select products from last session
    final last = widget.lastSession;
    if (last != null) {
      for (final e in last.entries) {
        _selected.add(e.productId);
        _quantities[e.productId] = e.initialQuantity;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione ao menos um produto')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final catalog = ref.read(stockCatalogProvider).valueOrNull ?? [];

    final selections = _selected
        .map((id) {
          try {
            final product = catalog.firstWhere((p) => p.id == id);
            return (product: product, quantity: _quantities[id] ?? 50);
          } catch (_) {
            return null;
          }
        })
        .whereType<({StockProductEntity product, int quantity})>()
        .toList();

    final error = await ref
        .read(stockSessionProvider.notifier)
        .startDay(selections);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _createProduct() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome do produto')),
      );
      return;
    }
    final product = await ref
        .read(stockCatalogProvider.notifier)
        .addProduct(name: name, emoji: _newEmoji, defaultQuantity: 50);
    setState(() {
      _selected.add(product.id);
      _quantities[product.id] = 50;
      _showNewForm = false;
      _nameCtrl.clear();
      _newEmoji = '📦';
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(stockCatalogProvider);
    final catalog = catalogAsync.valueOrNull ?? [];
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(bottom: bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Iniciar Dia',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Selecione os produtos e informe as quantidades',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Content
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.55,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (catalog.isEmpty && !_showNewForm) ...[
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Nenhum produto cadastrado ainda.\nCrie o primeiro produto!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                  ] else
                    ...catalog.map(
                      (product) => _ProductSelectionTile(
                        product: product,
                        isSelected: _selected.contains(product.id),
                        quantity: _quantities[product.id] ?? product.defaultQuantity,
                        onToggle: (selected) {
                          setState(() {
                            if (selected) {
                              _selected.add(product.id);
                              _quantities[product.id] ??=
                                  product.defaultQuantity;
                            } else {
                              _selected.remove(product.id);
                            }
                          });
                        },
                        onQuantityChanged: (qty) {
                          setState(() => _quantities[product.id] = qty);
                        },
                        onDelete: () async {
                          await ref
                              .read(stockCatalogProvider.notifier)
                              .removeProduct(product.id);
                          setState(() {
                            _selected.remove(product.id);
                            _quantities.remove(product.id);
                          });
                        },
                      ),
                    ),
                  // New product form
                  if (_showNewForm) ...[
                    const SizedBox(height: 8),
                    _NewProductForm(
                      nameCtrl: _nameCtrl,
                      selectedEmoji: _newEmoji,
                      emojis: _emojis,
                      onEmojiSelected: (e) => setState(() => _newEmoji = e),
                      onConfirm: _createProduct,
                      onCancel: () =>
                          setState(() => _showNewForm = false),
                    ),
                  ],
                  const SizedBox(height: 8),
                  // Add product button
                  if (!_showNewForm)
                    TextButton.icon(
                      onPressed: () => setState(() => _showNewForm = true),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Cadastrar novo produto'),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          // Action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _isLoading ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: (_isLoading || _selected.isEmpty)
                        ? null
                        : _confirm,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white),
                          )
                        : Text(
                            _selected.isEmpty
                                ? 'Selecione produtos'
                                : 'Iniciar Dia (${_selected.length})',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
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

// ────────────────────────────────────────────────────────────────────────────
// Product selection tile (inside start-day sheet)
// ────────────────────────────────────────────────────────────────────────────

class _ProductSelectionTile extends StatelessWidget {
  final StockProductEntity product;
  final bool isSelected;
  final int quantity;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onDelete;

  const _ProductSelectionTile({
    required this.product,
    required this.isSelected,
    required this.quantity,
    required this.onToggle,
    required this.onQuantityChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.06)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.divider,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          // Tap area to toggle selection
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onToggle(!isSelected),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Text(product.emoji,
                      style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      product.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onDelete,
                    child: const Icon(Icons.delete_outline,
                        size: 18, color: AppColors.textHint),
                  ),
                  const SizedBox(width: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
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
          // Quantity stepper (expanded when selected)
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: isSelected
                ? Padding(
                    padding:
                        const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    child: Row(
                      children: [
                        Text(
                          'Quantidade:',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                        const Spacer(),
                        _InlineQtyStepper(
                          value: quantity,
                          onChanged: onQuantityChanged,
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Inline quantity stepper
// ────────────────────────────────────────────────────────────────────────────

class _InlineQtyStepper extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const _InlineQtyStepper({required this.value, required this.onChanged});

  @override
  State<_InlineQtyStepper> createState() => _InlineQtyStepperState();
}

class _InlineQtyStepperState extends State<_InlineQtyStepper> {
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value.toString());
  }

  @override
  void didUpdateWidget(_InlineQtyStepper old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      final newText = widget.value.toString();
      if (_ctrl.text != newText) _ctrl.text = newText;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _commit() {
    final v = int.tryParse(_ctrl.text);
    if (v != null && v >= 0) {
      widget.onChanged(v);
    } else {
      _ctrl.text = widget.value.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SmallStepBtn(
          icon: Icons.remove,
          onTap: widget.value > 0
              ? () => widget.onChanged(widget.value - 1)
              : null,
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 52,
          child: TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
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
        _SmallStepBtn(
          icon: Icons.add,
          onTap: () => widget.onChanged(widget.value + 1),
        ),
      ],
    );
  }
}

class _SmallStepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _SmallStepBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: onTap != null
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.divider,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16,
            color: onTap != null ? AppColors.primary : AppColors.textHint),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// New product inline form
// ────────────────────────────────────────────────────────────────────────────

class _NewProductForm extends StatelessWidget {
  final TextEditingController nameCtrl;
  final String selectedEmoji;
  final List<String> emojis;
  final ValueChanged<String> onEmojiSelected;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const _NewProductForm({
    required this.nameCtrl,
    required this.selectedEmoji,
    required this.emojis,
    required this.onEmojiSelected,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Novo produto',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          // Emoji picker
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: emojis.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, i) {
                final emoji = emojis[i];
                final selected = emoji == selectedEmoji;
                return GestureDetector(
                  onTap: () => onEmojiSelected(emoji),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : AppColors.divider,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(emoji,
                        style: const TextStyle(fontSize: 20)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          // Name field
          TextField(
            controller: nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Ex: Brigadeiro Belga',
              prefixText: '$selectedEmoji  ',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: onConfirm,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding:
                        const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Adicionar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Add-product-to-session sheet (mid-session)
// ────────────────────────────────────────────────────────────────────────────

class _AddProductToSessionSheet extends ConsumerStatefulWidget {
  final Set<String> existingProductIds;
  const _AddProductToSessionSheet({required this.existingProductIds});

  @override
  ConsumerState<_AddProductToSessionSheet> createState() =>
      _AddProductToSessionSheetState();
}

class _AddProductToSessionSheetState
    extends ConsumerState<_AddProductToSessionSheet> {
  String? _selectedId;
  int _qty = 50;
  bool _isLoading = false;
  bool _showNewForm = false;
  final _nameCtrl = TextEditingController();
  String _newEmoji = '📦';

  static const _emojis = [
    '🍫', '🍬', '🎂', '🧁', '🍰', '🍩', '🍪', '🍭',
    '🍡', '🎁', '🍦', '🍧', '🍨', '🍮', '🧇', '🍞',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_selectedId == null) return;
    setState(() => _isLoading = true);
    final catalog = ref.read(stockCatalogProvider).valueOrNull ?? [];
    try {
      final product = catalog.firstWhere((p) => p.id == _selectedId);
      final error = await ref
          .read(stockSessionProvider.notifier)
          .addProductToSession(product, _qty);
      if (!mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      } else {
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produto não encontrado')),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _createAndSelect() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final product = await ref
        .read(stockCatalogProvider.notifier)
        .addProduct(name: name, emoji: _newEmoji, defaultQuantity: _qty);
    setState(() {
      _selectedId = product.id;
      _showNewForm = false;
      _nameCtrl.clear();
      _newEmoji = '📦';
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = (ref.watch(stockCatalogProvider).valueOrNull ?? [])
        .where((p) => !widget.existingProductIds.contains(p.id))
        .toList();
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(bottom: bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              'Adicionar produto ao estoque',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const Divider(height: 1),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (catalog.isEmpty && !_showNewForm)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Todos os produtos já estão no estoque',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ...catalog.map(
                    (p) => RadioListTile<String>(
                      value: p.id,
                      groupValue: _selectedId,
                      onChanged: (v) => setState(() => _selectedId = v),
                      title: Row(
                        children: [
                          Text(p.emoji,
                              style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text(p.name),
                        ],
                      ),
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  if (_showNewForm) ...[
                    const SizedBox(height: 8),
                    _NewProductForm(
                      nameCtrl: _nameCtrl,
                      selectedEmoji: _newEmoji,
                      emojis: _emojis,
                      onEmojiSelected: (e) =>
                          setState(() => _newEmoji = e),
                      onConfirm: _createAndSelect,
                      onCancel: () =>
                          setState(() => _showNewForm = false),
                    ),
                  ],
                  if (!_showNewForm)
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _showNewForm = true),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Cadastrar novo produto'),
                    ),
                  if (_selectedId != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('Quantidade:',
                            style: Theme.of(context).textTheme.bodyMedium),
                        const Spacer(),
                        _InlineQtyStepper(
                          value: _qty,
                          onChanged: (v) => setState(() => _qty = v),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: (_isLoading || _selectedId == null)
                        ? null
                        : _confirm,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white),
                          )
                        : const Text('Adicionar',
                            style: TextStyle(fontWeight: FontWeight.w600)),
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
