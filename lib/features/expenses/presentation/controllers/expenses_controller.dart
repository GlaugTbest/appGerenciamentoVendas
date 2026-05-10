import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/network_info.dart';
import '../../data/datasources/expenses_local_datasource.dart';
import '../../data/datasources/expenses_remote_datasource.dart';
import '../../data/repositories/expenses_repository_impl.dart';
import '../../domain/entities/expense_entity.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class ExpensesController extends AsyncNotifier<List<ExpenseEntity>> {
  late ExpensesRepository _repository;

  @override
  Future<List<ExpenseEntity>> build() async {
    _repository = ref.read(expensesRepositoryProvider);
    final user = ref.watch(currentUserProvider);
    if (user == null) return [];

    final result = await _repository.getExpenses(user.id);
    return result.data ?? [];
  }

  Future<String?> createExpense({
    required String productName,
    required double quantity,
    required double unitPrice,
    required ExpenseCategory category,
    required DateTime purchaseDate,
    String? notes,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return 'Usuário não autenticado';

    final expense = ExpenseEntity(
      id: '',
      userId: user.id,
      productName: productName,
      quantity: quantity,
      unitPrice: unitPrice,
      totalPrice: quantity * unitPrice,
      category: category,
      purchaseDate: purchaseDate,
      notes: notes,
      createdAt: DateTime.now(),
    );

    final result = await _repository.createExpense(expense);
    if (result.failure != null) return result.failure!.message;

    final current = state.valueOrNull ?? [];
    state = AsyncData([result.data!, ...current]);
    return null;
  }

  Future<String?> updateExpense(ExpenseEntity expense) async {
    final result = await _repository.updateExpense(expense);
    if (result.failure != null) return result.failure!.message;

    final current = state.valueOrNull ?? [];
    state = AsyncData(
      current.map((e) => e.id == expense.id ? result.data! : e).toList(),
    );
    return null;
  }

  Future<String?> deleteExpense(String expenseId) async {
    final failure = await _repository.deleteExpense(expenseId);
    if (failure != null) return failure.message;

    final current = state.valueOrNull ?? [];
    state = AsyncData(current.where((e) => e.id != expenseId).toList());
    return null;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await build());
  }
}

final expensesRemoteDatasourceProvider =
    Provider<ExpensesRemoteDatasource>((ref) {
  return ExpensesRemoteDatasourceImpl();
});

final expensesLocalDatasourceProvider =
    Provider<ExpensesLocalDatasource>((ref) {
  return ExpensesLocalDatasourceImpl();
});

final expensesRepositoryProvider = Provider<ExpensesRepository>((ref) {
  return ExpensesRepositoryImpl(
    remote: ref.read(expensesRemoteDatasourceProvider),
    local: ref.read(expensesLocalDatasourceProvider),
    network: ref.read(networkInfoProvider),
  );
});

final expensesControllerProvider =
    AsyncNotifierProvider<ExpensesController, List<ExpenseEntity>>(() {
  return ExpensesController();
});

final monthExpensesTotalProvider = Provider<double>((ref) {
  final expenses = ref.watch(expensesControllerProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return expenses
      .where((e) => e.purchaseDate.year == now.year && e.purchaseDate.month == now.month)
      .fold(0.0, (sum, e) => sum + e.totalPrice);
});
