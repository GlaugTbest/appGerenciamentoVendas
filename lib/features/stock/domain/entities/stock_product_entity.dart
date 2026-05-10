class StockProductEntity {
  final String id;
  final String name;
  final String emoji;
  final int defaultQuantity;
  final DateTime lastUsedAt;

  const StockProductEntity({
    required this.id,
    required this.name,
    required this.emoji,
    required this.defaultQuantity,
    required this.lastUsedAt,
  });

  StockProductEntity copyWith({
    String? name,
    String? emoji,
    int? defaultQuantity,
    DateTime? lastUsedAt,
  }) =>
      StockProductEntity(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        defaultQuantity: defaultQuantity ?? this.defaultQuantity,
        lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'defaultQuantity': defaultQuantity,
        'lastUsedAt': lastUsedAt.toIso8601String(),
      };

  factory StockProductEntity.fromJson(Map<String, dynamic> json) =>
      StockProductEntity(
        id: json['id'] as String,
        name: json['name'] as String,
        emoji: (json['emoji'] as String?) ?? '📦',
        defaultQuantity: (json['defaultQuantity'] as int?) ?? 50,
        lastUsedAt: DateTime.parse(json['lastUsedAt'] as String),
      );
}
