import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/settings_remote_datasource.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class SettingsController extends AsyncNotifier<SettingsEntity> {
  late SettingsRepository _repository;

  @override
  Future<SettingsEntity> build() async {
    _repository = ref.read(settingsRepositoryProvider);
    final user = ref.watch(currentUserProvider);
    if (user == null) return SettingsEntity.defaultSettings('');

    final result = await _repository.getSettings(user.id);
    return result.data ?? SettingsEntity.defaultSettings(user.id);
  }

  Future<String?> updateSettings(SettingsEntity settings) async {
    final result = await _repository.updateSettings(settings);
    if (result.failure != null) return result.failure!.message;
    state = AsyncData(result.data!);
    return null;
  }

  Future<String?> updatePrice(double newPrice) async {
    final current = state.valueOrNull;
    if (current == null) return 'Configurações não carregadas';
    return updateSettings(current.copyWith(
      brigadeiroPricePerUnit: newPrice,
      updatedAt: DateTime.now(),
    ));
  }

  Future<String?> toggleDarkMode(bool enabled) async {
    final current = state.valueOrNull;
    if (current == null) return null;
    return updateSettings(current.copyWith(
      darkMode: enabled,
      updatedAt: DateTime.now(),
    ));
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize in main()');
});

final settingsDatasourceProvider = Provider<SettingsRemoteDatasource>((ref) {
  final prefs = ref.read(sharedPreferencesProvider);
  return SettingsRemoteDatasourceImpl(prefs: prefs);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(
    datasource: ref.read(settingsDatasourceProvider),
  );
});

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, SettingsEntity>(() {
  return SettingsController();
});

final brigadeiroPriceProvider = Provider<double>((ref) {
  return ref
      .watch(settingsControllerProvider)
      .valueOrNull
      ?.brigadeiroPricePerUnit ?? 5.0;
});

final isDarkModeProvider = Provider<bool>((ref) {
  return ref.watch(settingsControllerProvider).valueOrNull?.darkMode ?? false;
});
