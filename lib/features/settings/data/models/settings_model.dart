import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/settings_entity.dart';

class SettingsModel {
  final String userId;
  final String appName;
  final double brigadeiroPricePerUnit;
  final bool darkMode;
  final String? logoUrl;
  final DateTime updatedAt;

  const SettingsModel({
    required this.userId,
    required this.appName,
    required this.brigadeiroPricePerUnit,
    required this.darkMode,
    this.logoUrl,
    required this.updatedAt,
  });

  factory SettingsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SettingsModel(
      userId: doc.id,
      appName: data['appName'] ?? 'Doce Controle',
      brigadeiroPricePerUnit:
          (data['brigadeiroPricePerUnit'] ?? 5.0).toDouble(),
      darkMode: data['darkMode'] ?? false,
      logoUrl: data['logoUrl'],
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'appName': appName,
        'brigadeiroPricePerUnit': brigadeiroPricePerUnit,
        'darkMode': darkMode,
        'logoUrl': logoUrl,
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  factory SettingsModel.fromEntity(SettingsEntity entity) => SettingsModel(
        userId: entity.userId,
        appName: entity.appName,
        brigadeiroPricePerUnit: entity.brigadeiroPricePerUnit,
        darkMode: entity.darkMode,
        logoUrl: entity.logoUrl,
        updatedAt: entity.updatedAt,
      );

  SettingsEntity toEntity() => SettingsEntity(
        userId: userId,
        appName: appName,
        brigadeiroPricePerUnit: brigadeiroPricePerUnit,
        darkMode: darkMode,
        logoUrl: logoUrl,
        updatedAt: updatedAt,
      );
}
