import '../../../../core/errors/failures.dart';
import '../entities/settings_entity.dart';

abstract class SettingsRepository {
  Future<({SettingsEntity? data, Failure? failure})> getSettings(String userId);
  Future<({SettingsEntity? data, Failure? failure})> updateSettings(SettingsEntity settings);
}
