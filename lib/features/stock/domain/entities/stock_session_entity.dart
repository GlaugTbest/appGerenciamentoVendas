import 'stock_entry_entity.dart';

class StockSessionEntity {
  final String id;
  final DateTime date;
  final bool isActive;
  final List<StockEntryEntity> entries;
  final DateTime createdAt;

  const StockSessionEntity({
    required this.id,
    required this.date,
    required this.isActive,
    required this.entries,
    required this.createdAt,
  });

  bool get hasLowStock => entries.any((e) => e.isLow);
  bool get hasEmptyStock => entries.any((e) => e.isEmpty);
  int get lowStockCount => entries.where((e) => e.isLow).length;
  int get emptyCount => entries.where((e) => e.isEmpty).length;
  int get totalItems => entries.fold(0, (sum, e) => sum + e.currentQuantity);
  int get alertCount => entries.where((e) => e.isLow || e.isEmpty).length;

  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  StockSessionEntity copyWith({
    bool? isActive,
    List<StockEntryEntity>? entries,
  }) =>
      StockSessionEntity(
        id: id,
        date: date,
        isActive: isActive ?? this.isActive,
        entries: entries ?? this.entries,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'isActive': isActive,
        'entries': entries.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory StockSessionEntity.fromJson(Map<String, dynamic> json) =>
      StockSessionEntity(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        isActive: (json['isActive'] as bool?) ?? false,
        entries: ((json['entries'] as List<dynamic>?) ?? [])
            .map((e) => StockEntryEntity.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
