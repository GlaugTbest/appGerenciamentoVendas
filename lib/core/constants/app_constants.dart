import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract class AppConstants {
  static String get appName => dotenv.env['APP_NAME'] ?? 'Doce Controle';
  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';
  static String get environment => dotenv.env['ENVIRONMENT'] ?? 'development';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String ordersCollection = 'orders';
  static const String expensesCollection = 'expenses';
  static const String settingsCollection = 'settings';

  // Hive boxes
  static const String ordersBox = 'orders_box';
  static const String expensesBox = 'expenses_box';
  static const String settingsBox = 'settings_box';

  // Stock (SharedPreferences keys)
  static const String stockCatalogKey = 'stock_catalog_v1';
  static const String stockSessionsKey = 'stock_sessions_v1';
  static const int stockLowThreshold = 10;

  // Defaults
  static const double defaultBrigadeiroPrice = 5.0;
  static const int animationDurationMs = 300;
  static const int splashDurationMs = 2000;

  // Mercado Pago
  static String get mpAccessToken =>
      dotenv.env['MERCADO_PAGO_ACCESS_TOKEN'] ?? '';
  static String get mpPublicKey => dotenv.env['MERCADO_PAGO_PUBLIC_KEY'] ?? '';
  static String get mpBaseUrl =>
      dotenv.env['MERCADO_PAGO_BASE_URL'] ?? 'https://api.mercadopago.com';
  static String get mpTestPayerEmail =>
      dotenv.env['MERCADO_PAGO_TEST_PAYER_EMAIL'] ?? '';

  // PIX
  static String get pixKey => dotenv.env['PIX_KEY'] ?? '';
}
