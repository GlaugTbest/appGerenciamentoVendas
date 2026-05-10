import 'package:uuid/uuid.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/expense_entity.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../datasources/expenses_local_datasource.dart';
import '../datasources/expenses_remote_datasource.dart';
import '../models/expense_model.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  final ExpensesRemoteDatasource _remote;
  final ExpensesLocalDatasource _local;
  final NetworkInfo _network;
  final Uuid _uuid;

  ExpensesRepositoryImpl({
    required ExpensesRemoteDatasource remote,
    required ExpensesLocalDatasource local,
    required NetworkInfo network,
    Uuid? uuid,
  })  : _remote = remote,
        _local = local,
        _network = network,
        _uuid = uuid ?? const Uuid();

  @override
  Future<({ExpenseEntity? data, Failure? failure})> createExpense(
      ExpenseEntity expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      final withId = ExpenseModel(
        id: _uuid.v4(),
        userId: model.userId,
        productName: model.productName,
        quantity: model.quantity,
        unitPrice: model.unitPrice,
        totalPrice: model.totalPrice,
        category: model.category,
        purchaseDate: model.purchaseDate,
        notes: model.notes,
        createdAt: model.createdAt,
      );

      // Salva localmente sempre — garante persistência mesmo offline
      await _local.cacheExpense(withId);

      if (await _network.isConnected) {
        await _remote.createExpense(withId);
      }
      return (data: withId.toEntity(), failure: null);
    } on ServerException catch (e) {
      return (data: null, failure: ServerFailure(message: e.message));
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<({List<ExpenseEntity>? data, Failure? failure})> getExpenses(
    String userId, {
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      if (await _network.isConnected) {
        final models =
            await _remote.getExpenses(userId, from: from, to: to);
        await _local.cacheExpenses(models);
        return (
          data: models.map((m) => m.toEntity()).toList(),
          failure: null
        );
      } else {
        final cached = await _local.getCachedExpenses();
        return (
          data: cached.map((m) => m.toEntity()).toList(),
          failure: null
        );
      }
    } on ServerException catch (e) {
      // Firestore falhou (ex: índice ausente ou offline) — usa cache local
      try {
        final cached = await _local.getCachedExpenses();
        return (
          data: cached.map((m) => m.toEntity()).toList(),
          failure: null
        );
      } catch (_) {
        return (data: null, failure: ServerFailure(message: e.message));
      }
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<({ExpenseEntity? data, Failure? failure})> updateExpense(
      ExpenseEntity expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      await _local.cacheExpense(model);
      if (await _network.isConnected) {
        await _remote.updateExpense(model);
      }
      return (data: expense, failure: null);
    } on ServerException catch (e) {
      return (data: null, failure: ServerFailure(message: e.message));
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Failure?> deleteExpense(String expenseId) async {
    try {
      await _local.deleteExpenseFromCache(expenseId);
      if (await _network.isConnected) {
        await _remote.deleteExpense(expenseId);
      }
      return null;
    } on ServerException catch (e) {
      return ServerFailure(message: e.message);
    } catch (e) {
      return UnknownFailure(message: e.toString());
    }
  }
}
