import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_remote_datasource.dart';
import '../models/settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsRemoteDatasource _datasource;

  SettingsRepositoryImpl({required SettingsRemoteDatasource datasource})
      : _datasource = datasource;

  @override
  Future<({SettingsEntity? data, Failure? failure})> getSettings(
      String userId) async {
    try {
      final model = await _datasource.getSettings(userId);
      return (data: model.toEntity(), failure: null);
    } on ServerException catch (e) {
      return (data: null, failure: ServerFailure(message: e.message));
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<({SettingsEntity? data, Failure? failure})> updateSettings(
      SettingsEntity settings) async {
    try {
      final model = SettingsModel.fromEntity(settings);
      final updated = await _datasource.updateSettings(model);
      return (data: updated.toEntity(), failure: null);
    } on ServerException catch (e) {
      return (data: null, failure: ServerFailure(message: e.message));
    } catch (e) {
      return (data: null, failure: UnknownFailure(message: e.toString()));
    }
  }
}
