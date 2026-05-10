import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../data/datasources/mercado_pago_datasource.dart';
import '../../data/repositories/pix_repository_impl.dart';
import '../../domain/entities/pix_entity.dart';
import '../../domain/repositories/pix_repository.dart';
import '../../../orders/presentation/controllers/orders_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class PixState {
  final PixEntity? pix;
  final bool isLoading;
  final String? error;

  const PixState({this.pix, this.isLoading = false, this.error});

  PixState copyWith({PixEntity? pix, bool? isLoading, String? error}) {
    return PixState(
      pix: pix ?? this.pix,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class PixController extends Notifier<PixState> {
  late PixRepository _repository;
  Timer? _pollTimer;

  @override
  PixState build() {
    _repository = ref.read(pixRepositoryProvider);
    ref.onDispose(() => _pollTimer?.cancel());
    return const PixState();
  }

  Future<void> generatePix({
    required String orderId,
    required double amount,
    required String description,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final user = ref.read(currentUserProvider);
    // Em modo de teste, usa o e-mail do usuário comprador de teste do Mercado Pago.
    // Em produção, usa o e-mail real do usuário autenticado.
    final testEmail = AppConstants.mpTestPayerEmail;
    final isTest = AppConstants.environment != 'production';
    final email = (isTest && testEmail.isNotEmpty)
        ? testEmail
        : (user?.email ?? 'pagador@docescontrole.com');

    final result = await _repository.createPixPayment(
      orderId: orderId,
      amount: amount,
      description: description,
      payerEmail: email,
    );

    if (result.failure != null) {
      state = state.copyWith(isLoading: false, error: result.failure!.message);
      return;
    }

    state = state.copyWith(isLoading: false, pix: result.data);
    _startPolling(orderId);
  }

  void _startPolling(String orderId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final current = state.pix;
      if (current == null || !current.status.isPending) {
        _pollTimer?.cancel();
        return;
      }

      final result = await _repository.getPaymentStatus(current.id);
      if (result.data != null && result.data!.status != current.status) {
        state = state.copyWith(pix: result.data);

        if (result.data!.status.isApproved) {
          _pollTimer?.cancel();
          await ref
              .read(ordersControllerProvider.notifier)
              .markAsPaid(orderId, pixId: current.id);
        }
      }
    });
  }

  void reset() {
    _pollTimer?.cancel();
    state = const PixState();
  }
}

final pixDatasourceProvider = Provider<MercadoPagoDatasource>((ref) {
  return MercadoPagoDatasourceImpl();
});

final pixRepositoryProvider = Provider<PixRepository>((ref) {
  return PixRepositoryImpl(datasource: ref.read(pixDatasourceProvider));
});

final pixControllerProvider = NotifierProvider<PixController, PixState>(() {
  return PixController();
});
