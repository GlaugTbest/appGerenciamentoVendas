import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/expense_model.dart';

abstract class ExpensesLocalDatasource {
  Future<void> cacheExpenses(List<ExpenseModel> expenses);
  Future<List<ExpenseModel>> getCachedExpenses();
  Future<void> cacheExpense(ExpenseModel expense);
  Future<void> deleteExpenseFromCache(String id);
}

class ExpensesLocalDatasourceImpl implements ExpensesLocalDatasource {
  Box<ExpenseModel> get _box =>
      Hive.box<ExpenseModel>(AppConstants.expensesBox);

  @override
  Future<void> cacheExpenses(List<ExpenseModel> expenses) async {
    try {
      await _box.clear();
      await _box.putAll({for (final e in expenses) e.id: e});
    } catch (e) {
      throw CacheException(message: 'Erro ao salvar gastos localmente');
    }
  }

  @override
  Future<List<ExpenseModel>> getCachedExpenses() async {
    try {
      return _box.values.toList()
        ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
    } catch (e) {
      throw CacheException(message: 'Erro ao ler gastos do cache');
    }
  }

  @override
  Future<void> cacheExpense(ExpenseModel expense) async {
    try {
      await _box.put(expense.id, expense);
    } catch (e) {
      throw CacheException(message: 'Erro ao salvar gasto localmente');
    }
  }

  @override
  Future<void> deleteExpenseFromCache(String id) async {
    try {
      await _box.delete(id);
    } catch (e) {
      throw CacheException(message: 'Erro ao excluir gasto do cache');
    }
  }
}
