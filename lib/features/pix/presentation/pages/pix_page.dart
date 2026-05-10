import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../orders/presentation/controllers/orders_controller.dart';
import '../../../orders/domain/entities/order_entity.dart';

class PixPage extends ConsumerStatefulWidget {
  final String orderId;

  const PixPage({super.key, required this.orderId});

  @override
  ConsumerState<PixPage> createState() => _PixPageState();
}

class _PixPageState extends ConsumerState<PixPage> {
  OrderEntity? _order;
  bool _paid = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orders = ref.read(ordersControllerProvider).valueOrNull ?? [];
      setState(() {
        _order = orders.where((o) => o.id == widget.orderId).firstOrNull;
      });
    });
  }

  Future<void> _markAsPaid() async {
    final error = await ref
        .read(ordersControllerProvider.notifier)
        .markAsPaid(widget.orderId);

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao confirmar: $error'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _paid = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pagamento PIX')),
      body: _paid
          ? _ApprovedBanner()
          : _PixContent(order: _order, onMarkAsPaid: _markAsPaid),
    );
  }
}

class _PixContent extends StatelessWidget {
  final OrderEntity? order;
  final VoidCallback onMarkAsPaid;

  const _PixContent({this.order, required this.onMarkAsPaid});

  @override
  Widget build(BuildContext context) {
    final pixKey = AppConstants.pixKey;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // QR Code estático
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/pix_qrcode.png',
                width: 240,
                height: 240,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (order != null) ...[
            Text(
              AppFormatters.currency(order!.totalPrice),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              order!.customerName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${order!.quantity} brigadeiro(s)',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.infoLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.info, size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Mostre o QR Code para o cliente escanear.',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.info,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (pixKey.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: pixKey));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Chave PIX copiada!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copiar chave PIX'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Confirmar pagamento recebido',
            icon: Icons.check_circle_rounded,
            onPressed: onMarkAsPaid,
          ),
        ],
      ),
    );
  }
}

class _ApprovedBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 32),
        Container(
          width: 100,
          height: 100,
          decoration: const BoxDecoration(
            color: AppColors.successLight,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_rounded,
              size: 56, color: AppColors.success),
        ),
        const SizedBox(height: 24),
        Text(
          'Pagamento confirmado!',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: AppColors.success),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'O pagamento via PIX foi recebido com sucesso.',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        AppButton(
          label: 'Voltar aos pedidos',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icons.arrow_back_rounded,
        ),
      ],
    );
  }
}
