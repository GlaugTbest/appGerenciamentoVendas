class StockEntryEntity {
  final String id;
  final String productId;
  final String productName;
  final String emoji;
  final int initialQuantity;
  final int currentQuantity;

  const StockEntryEntity({
    required this.id,
    required this.productId,
    required this.productName,
    required this.emoji,
    required this.initialQuantity,
    required this.currentQuantity,
  });

  bool get isLow => currentQuantity > 0 && currentQuantity < 10;
  bool get isEmpty => currentQuantity == 0;
  double get percentRemaining =>
      initialQuantity == 0 ? 0.0 : (currentQuantity / initialQuantity).clamp(0.0, 1.0);

  StockEntryEntity copyWith({int? currentQuantity}) => StockEntryEntity(
        id: id,
        productId: productId,
        productName: productName,
        emoji: emoji,
        initialQuantity: initialQuantity,
        currentQuantity: currentQuantity ?? this.currentQuantity,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'productName': productName,
        'emoji': emoji,
        'initialQuantity': initialQuantity,
        'currentQuantity': currentQuantity,
      };

  factory StockEntryEntity.fromJson(Map<String, dynamic> json) =>
      StockEntryEntity(
        id: json['id'] as String,
        productId: json['productId'] as String,
        productName: json['productName'] as String,
        emoji: (json['emoji'] as String?) ?? '📦',
        initialQuantity: (json['initialQuantity'] as int?) ?? 0,
        currentQuantity: (json['currentQuantity'] as int?) ?? 0,
      );
}
