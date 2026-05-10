import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/settings_model.dart';
import '../../domain/entities/settings_entity.dart';

abstract class SettingsRemoteDatasource {
  Future<SettingsModel> getSettings(String userId);
  Future<SettingsModel> updateSettings(SettingsModel settings);
}

class SettingsRemoteDatasourceImpl implements SettingsRemoteDatasource {
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;

  SettingsRemoteDatasourceImpl({
    FirebaseFirestore? firestore,
    required SharedPreferences prefs,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _prefs = prefs;

  CollectionReference get _collection =>
      _firestore.collection(AppConstants.settingsCollection);

  @override
  Future<SettingsModel> getSettings(String userId) async {
    try {
      final doc = await _collection.doc(userId).get();
      if (!doc.exists) {
        final defaults = SettingsEntity.defaultSettings(userId);
        final model = SettingsModel.fromEntity(defaults);
        await _collection.doc(userId).set(model.toFirestore());
        return model;
      }
      return SettingsModel.fromFirestore(doc);
    } on FirebaseException catch (_) {
      // Return defaults from local prefs if offline
      return SettingsModel(
        userId: userId,
        appName: _prefs.getString('appName') ?? 'Doce Controle',
        brigadeiroPricePerUnit:
            _prefs.getDouble('brigadeiroPricePerUnit') ?? 5.0,
        darkMode: _prefs.getBool('darkMode') ?? false,
        updatedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<SettingsModel> updateSettings(SettingsModel settings) async {
    try {
      await _collection
          .doc(settings.userId)
          .set(settings.toFirestore(), SetOptions(merge: true));
      await _prefs.setString('appName', settings.appName);
      await _prefs.setDouble(
          'brigadeiroPricePerUnit', settings.brigadeiroPricePerUnit);
      await _prefs.setBool('darkMode', settings.darkMode);
      return settings;
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Erro ao salvar configurações');
    }
  }
}
