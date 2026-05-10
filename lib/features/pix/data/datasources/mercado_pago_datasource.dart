import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/pix_model.dart';

abstract class MercadoPagoDatasource {
  Future<PixModel> createPixPayment({
    required String orderId,
    required double amount,
    required String description,
    required String payerEmail,
  });
  Future<PixModel> getPaymentStatus(String paymentId);
}

class MercadoPagoDatasourceImpl implements MercadoPagoDatasource {
  final Dio _dio;
  final _uuid = const Uuid();

  MercadoPagoDatasourceImpl({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: AppConstants.mpBaseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              headers: {
                'Authorization': 'Bearer ${AppConstants.mpAccessToken}',
                'Content-Type': 'application/json',
              },
            ));

  @override
  Future<PixModel> createPixPayment({
    required String orderId,
    required double amount,
    required String description,
    required String payerEmail,
  }) async {
    // PIX não pode ser testado com credenciais de sandbox do Mercado Pago.
    // Em desenvolvimento, retorna um mock para permitir testar a UI sem credencial de produção.
    if (AppConstants.environment != 'production') {
      await Future.delayed(const Duration(milliseconds: 800));
      return PixModel.mock(orderId: orderId, amount: amount);
    }

    try {
      final response = await _dio.post(
        '/v1/payments',
        options: Options(
          headers: {
            // Obrigatório na API atual do Mercado Pago para evitar duplicatas
            'X-Idempotency-Key': _uuid.v4(),
          },
        ),
        data: {
          'transaction_amount': amount,
          'description': description,
          'payment_method_id': 'pix',
          'external_reference': orderId,
          'payer': {
            'email': payerEmail,
            // CPF de teste obrigatório para PIX em ambiente de sandbox
            'identification': {
              'type': 'CPF',
              'number': '19119119100',
            },
          },
        },
      );

      if (response.statusCode == 201) {
        return PixModel.fromMercadoPago(response.data, orderId);
      }

      throw PixException(
        message: 'Erro ao gerar PIX (${response.statusCode})',
        code: response.statusCode?.toString(),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      // Extrai mensagem de erro detalhada da resposta do MP
      final msg = data is Map
          ? (data['message'] ?? data['error'] ?? e.message ?? 'Erro de rede')
          : (e.message ?? 'Erro de rede');
      throw PixException(message: msg.toString());
    }
  }

  @override
  Future<PixModel> getPaymentStatus(String paymentId) async {
    try {
      final response = await _dio.get('/v1/payments/$paymentId');
      if (response.statusCode == 200) {
        return PixModel.fromMercadoPagoStatus(response.data);
      }
      throw PixException(
        message: 'Erro ao verificar status do pagamento',
        code: response.statusCode?.toString(),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map
          ? (data['message'] ?? data['error'] ?? e.message ?? 'Erro de rede')
          : (e.message ?? 'Erro de rede');
      throw PixException(message: msg.toString());
    }
  }
}
