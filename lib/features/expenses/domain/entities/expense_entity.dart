enum ExpenseCategory {
  ingredients,
  packaging,
  equipment,
  transport,
  marketing,
  other,
}

extension ExpenseCategoryExt on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.ingredients: return 'Ingredientes';
      case ExpenseCategory.packaging: return 'Embalagens';
      case ExpenseCategory.equipment: return 'Equipamentos';
      case ExpenseCategory.transport: return 'Transporte';
      case ExpenseCategory.marketing: return 'Marketing';
      case ExpenseCategory.other: return 'Outros';
    }
  }

  String get emoji {
    switch (this) {
      case ExpenseCategory.ingredients: return '🧁';
      case ExpenseCategory.packaging: return '📦';
      case ExpenseCategory.equipment: return '🔧';
      case ExpenseCategory.transport: return '🚗';
      case ExpenseCategory.marketing: return '📣';
      case ExpenseCategory.other: return '💼';
    }
  }
}

class ExpenseEntity {
  final String id;
  final String userId;
  final String productName;
  final double quantity;
  final double unitPrice;
  final double totalPrice;
  final ExpenseCategory category;
  final DateTime purchaseDate;
  final String? notes;
  final DateTime createdAt;

  const ExpenseEntity({
    required this.id,
    required this.userId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.category,
    required this.purchaseDate,
    this.notes,
    required this.createdAt,
  });

  ExpenseEntity copyWith({
    String? productName,
    double? quantity,
    double? unitPrice,
    double? totalPrice,
    ExpenseCategory? category,
    DateTime? purchaseDate,
    String? notes,
  }) {
    return ExpenseEntity(
      id: id,
      userId: userId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      category: category ?? this.category,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }
}
