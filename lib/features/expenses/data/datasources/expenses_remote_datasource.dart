import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/expense_model.dart';

abstract class ExpensesRemoteDatasource {
  Future<ExpenseModel> createExpense(ExpenseModel expense);
  Future<List<ExpenseModel>> getExpenses(String userId, {DateTime? from, DateTime? to});
  Future<ExpenseModel> updateExpense(ExpenseModel expense);
  Future<void> deleteExpense(String expenseId);
}

class ExpensesRemoteDatasourceImpl implements ExpensesRemoteDatasource {
  final FirebaseFirestore _firestore;

  ExpensesRemoteDatasourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _collection =>
      _firestore.collection(AppConstants.expensesCollection);

  @override
  Future<ExpenseModel> createExpense(ExpenseModel expense) async {
    try {
      await _collection.doc(expense.id).set(expense.toFirestore());
      return expense;
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao criar gasto');
    }
  }

  @override
  Future<List<ExpenseModel>> getExpenses(
    String userId, {
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      Query query = _collection
          .where('userId', isEqualTo: userId)
          .orderBy('purchaseDate', descending: true);

      if (from != null) {
        query = query.where('purchaseDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(from));
      }
      if (to != null) {
        query = query.where('purchaseDate',
            isLessThanOrEqualTo: Timestamp.fromDate(to));
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((d) => ExpenseModel.fromFirestore(d))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao buscar gastos');
    }
  }

  @override
  Future<ExpenseModel> updateExpense(ExpenseModel expense) async {
    try {
      await _collection.doc(expense.id).update(expense.toFirestore());
      return expense;
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao atualizar gasto');
    }
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    try {
      await _collection.doc(expenseId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao excluir gasto');
    }
  }
}
