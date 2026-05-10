import '../../../../core/errors/failures.dart';
import '../entities/expense_entity.dart';

abstract class ExpensesRepository {
  Future<({ExpenseEntity? data, Failure? failure})> createExpense(ExpenseEntity expense);
  Future<({List<ExpenseEntity>? data, Failure? failure})> getExpenses(
    String userId, {
    DateTime? from,
    DateTime? to,
  });
  Future<({ExpenseEntity? data, Failure? failure})> updateExpense(ExpenseEntity expense);
  Future<Failure?> deleteExpense(String expenseId);
}
