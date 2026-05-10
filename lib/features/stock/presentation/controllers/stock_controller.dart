import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../features/settings/presentation/controllers/settings_controller.dart';
import '../../data/datasources/stock_local_datasource.dart';
import '../../domain/entities/stock_entry_entity.dart';
import '../../domain/entities/stock_product_entity.dart';
import '../../domain/entities/stock_session_entity.dart';

// ── Datasource provider ──────────────────────────────────────────────────────

final stockLocalDatasourceProvider = Provider<StockLocalDatasource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return StockLocalDatasource(prefs);
});

// ── Active session ───────────────────────────────────────────────────────────

final stockSessionProvider =
    AsyncNotifierProvider<StockSessionNotifier, StockSessionEntity?>(
  StockSessionNotifier.new,
);

class StockSessionNotifier extends AsyncNotifier<StockSessionEntity?> {
  late StockLocalDatasource _ds;

  @override
  Future<StockSessionEntity?> build() async {
    _ds = ref.watch(stockLocalDatasourceProvider);
    return _ds.getActiveSession();
  }

  /// Starts a new day. Only one active session is allowed at a time.
  Future<String?> startDay(
    List<({StockProductEntity product, int quantity})> selections,
  ) async {
    if (selections.isEmpty) return 'Selecione ao menos um produto';

    // Block if there is already an active session
    if (state.valueOrNull != null) {
      return 'Encerre o dia atual antes de iniciar um novo';
    }

    state = const AsyncLoading();
    try {
      const uuid = Uuid();
      final now = DateTime.now();

      final entries = selections
          .map(
            (s) => StockEntryEntity(
              id: uuid.v4(),
              productId: s.product.id,
              productName: s.product.name,
              emoji: s.product.emoji,
              initialQuantity: s.quantity,
              currentQuantity: s.quantity,
            ),
          )
          .toList();

      final session = StockSessionEntity(
        id: uuid.v4(),
        date: now,
        isActive: true,
        entries: entries,
        createdAt: now,
      );

      final sessions = _ds.getSessions();
      sessions.add(session);
      await _ds.saveSessions(sessions);

      // Update catalog with last-used time and default quantity
      final catalog = _ds.getCatalog();
      for (final sel in selections) {
        final idx = catalog.indexWhere((p) => p.id == sel.product.id);
        if (idx >= 0) {
          catalog[idx] = catalog[idx].copyWith(
            defaultQuantity: sel.quantity,
            lastUsedAt: now,
          );
        }
      }
      await _ds.saveCatalog(catalog);

      state = AsyncData(session);
      ref.invalidate(stockCatalogProvider);
      return null;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return 'Erro ao iniciar o dia. Tente novamente.';
    }
  }

  /// Updates the current quantity of a stock entry.
  Future<void> updateEntryQuantity(String entryId, int newQuantity) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final qty = newQuantity.clamp(0, 9999);
    final updatedEntries = current.entries.map((e) {
      if (e.id == entryId) return e.copyWith(currentQuantity: qty);
      return e;
    }).toList();

    final updated = current.copyWith(entries: updatedEntries);
    await _persistSession(updated);
    state = AsyncData(updated);
  }

  /// Adds a product mid-session (e.g. restocked or new item).
  Future<String?> addProductToSession(
    StockProductEntity product,
    int quantity,
  ) async {
    final current = state.valueOrNull;
    if (current == null) return 'Nenhum dia iniciado';
    if (current.entries.any((e) => e.productId == product.id)) {
      return 'Produto já está no estoque de hoje';
    }

    const uuid = Uuid();
    final newEntry = StockEntryEntity(
      id: uuid.v4(),
      productId: product.id,
      productName: product.name,
      emoji: product.emoji,
      initialQuantity: quantity,
      currentQuantity: quantity,
    );

    final updated = current.copyWith(
      entries: [...current.entries, newEntry],
    );
    await _persistSession(updated);
    state = AsyncData(updated);
    return null;
  }

  /// Closes the current day session. After this, a new day can be started.
  Future<void> closeDay() async {
    final current = state.valueOrNull;
    if (current == null) return;
    final closed = current.copyWith(isActive: false);
    await _persistSession(closed);
    // Null = no active session → allows starting a new day immediately
    state = const AsyncData(null);
  }

  Future<void> _persistSession(StockSessionEntity session) async {
    final sessions = _ds.getSessions();
    final idx = sessions.indexWhere((s) => s.id == session.id);
    if (idx >= 0) {
      sessions[idx] = session;
    } else {
      sessions.add(session);
    }
    await _ds.saveSessions(sessions);
  }
}

// ── Product catalog ──────────────────────────────────────────────────────────

final stockCatalogProvider =
    AsyncNotifierProvider<StockCatalogNotifier, List<StockProductEntity>>(
  StockCatalogNotifier.new,
);

class StockCatalogNotifier extends AsyncNotifier<List<StockProductEntity>> {
  late StockLocalDatasource _ds;

  @override
  Future<List<StockProductEntity>> build() async {
    _ds = ref.watch(stockLocalDatasourceProvider);
    return _ds.getCatalog();
  }

  Future<StockProductEntity> addProduct({
    required String name,
    required String emoji,
    int defaultQuantity = 50,
  }) async {
    const uuid = Uuid();
    final product = StockProductEntity(
      id: uuid.v4(),
      name: name.trim(),
      emoji: emoji,
      defaultQuantity: defaultQuantity,
      lastUsedAt: DateTime.now(),
    );
    final catalog = _ds.getCatalog()..add(product);
    await _ds.saveCatalog(catalog);
    state = AsyncData(List.from(catalog));
    return product;
  }

  Future<void> removeProduct(String productId) async {
    final catalog = _ds.getCatalog()
      ..removeWhere((p) => p.id == productId);
    await _ds.saveCatalog(catalog);
    state = AsyncData(List.from(catalog));
  }

  Future<void> refresh() async {
    state = AsyncData(_ds.getCatalog());
  }
}

// ── Derived providers ────────────────────────────────────────────────────────

/// Most recent closed session — used for product suggestions when starting a new day.
/// Re-evaluates whenever the active session changes (e.g. after closeDay).
final lastSessionProvider = Provider<StockSessionEntity?>((ref) {
  ref.watch(stockSessionProvider); // re-eval when session state changes
  final ds = ref.read(stockLocalDatasourceProvider);
  return ds.getLastClosedSession();
});

/// Whether today's stock has any low/empty items.
final stockAlertCountProvider = Provider<int>((ref) {
  final session = ref.watch(stockSessionProvider).valueOrNull;
  return session?.alertCount ?? 0;
});
