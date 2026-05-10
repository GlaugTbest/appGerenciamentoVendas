class SettingsEntity {
  final String userId;
  final String appName;
  final double brigadeiroPricePerUnit;
  final bool darkMode;
  final String? logoUrl;
  final DateTime updatedAt;

  const SettingsEntity({
    required this.userId,
    required this.appName,
    required this.brigadeiroPricePerUnit,
    required this.darkMode,
    this.logoUrl,
    required this.updatedAt,
  });

  SettingsEntity copyWith({
    String? appName,
    double? brigadeiroPricePerUnit,
    bool? darkMode,
    String? logoUrl,
    DateTime? updatedAt,
  }) {
    return SettingsEntity(
      userId: userId,
      appName: appName ?? this.appName,
      brigadeiroPricePerUnit:
          brigadeiroPricePerUnit ?? this.brigadeiroPricePerUnit,
      darkMode: darkMode ?? this.darkMode,
      logoUrl: logoUrl ?? this.logoUrl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static SettingsEntity defaultSettings(String userId) => SettingsEntity(
        userId: userId,
        appName: 'Doce Controle',
        brigadeiroPricePerUnit: 5.0,
        darkMode: false,
        updatedAt: DateTime.now(),
      );
}
