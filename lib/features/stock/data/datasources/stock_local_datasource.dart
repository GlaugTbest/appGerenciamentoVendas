import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/stock_product_entity.dart';
import '../../domain/entities/stock_session_entity.dart';

class StockLocalDatasource {
  static const String _catalogKey = 'stock_catalog_v1';
  static const String _sessionsKey = 'stock_sessions_v1';

  final SharedPreferences prefs;

  StockLocalDatasource(this.prefs);

  List<StockProductEntity> getCatalog() {
    final raw = prefs.getString(_catalogKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final catalog = list
          .map((e) => StockProductEntity.fromJson(e as Map<String, dynamic>))
          .toList();
      catalog.sort((a, b) => b.lastUsedAt.compareTo(a.lastUsedAt));
      return catalog;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCatalog(List<StockProductEntity> products) async {
    await prefs.setString(
      _catalogKey,
      jsonEncode(products.map((e) => e.toJson()).toList()),
    );
  }

  List<StockSessionEntity> getSessions() {
    final raw = prefs.getString(_sessionsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => StockSessionEntity.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSessions(List<StockSessionEntity> sessions) async {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    // Always keep active sessions, prune only old closed ones
    final filtered = sessions
        .where((s) => s.isActive || s.date.isAfter(cutoff))
        .toList();
    await prefs.setString(
      _sessionsKey,
      jsonEncode(filtered.map((e) => e.toJson()).toList()),
    );
  }

  /// Returns the currently active session (regardless of date).
  StockSessionEntity? getActiveSession() {
    final sessions = getSessions();
    try {
      return sessions.firstWhere((s) => s.isActive);
    } catch (_) {
      return null;
    }
  }

  /// Returns the most recent closed session for product suggestions.
  StockSessionEntity? getLastClosedSession() {
    final closed = getSessions().where((s) => !s.isActive).toList();
    if (closed.isEmpty) return null;
    closed.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return closed.first;
  }
}
