import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/pix_entity.dart';
import '../../domain/repositories/pix_repository.dart';
import '../datasources/mercado_pago_datasource.dart';

class PixRepositoryImpl implements PixRepository {
  final MercadoPagoDatasource _datasource;

  PixRepositoryImpl({required MercadoPagoDatasource datasource})
      : _datasource = datasource;

  @override
  Future<({PixEntity? data, Failure? failure})> createPixPayment({
    required String orderId,
    required double amount,
    required String description,
    required String payerEmail,
  }) async {
    try {
      final model = await _datasource.createPixPayment(
        orderId: orderId,
        amount: amount,
        description: description,
        payerEmail: payerEmail,
      );
      return (data: model.toEntity(), failure: null);
    } on PixException catch (e) {
      return (data: null, failure: PixFailure(message: e.message));
    } on NetworkException catch (e) {
      return (data: null, failure: NetworkFailure(message: e.message));
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<({PixEntity? data, Failure? failure})> getPaymentStatus(
      String paymentId) async {
    try {
      final model = await _datasource.getPaymentStatus(paymentId);
      return (data: model.toEntity(), failure: null);
    } on PixException catch (e) {
      return (data: null, failure: PixFailure(message: e.message));
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }
}
