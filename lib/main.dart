import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'features/orders/data/models/order_model.dart';
import 'features/expenses/data/models/expense_model.dart';
import 'features/settings/presentation/controllers/settings_controller.dart';
import 'shared/services/app_router.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? fatalError;
  SharedPreferences? prefs;

  try {
    await initializeDateFormatting('pt_BR', null);
  } catch (e) {
    debugPrint('initializeDateFormatting falhou: $e');
  }

  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('.env não carregado: $e');
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    fatalError = 'Erro Firebase: $e';
  }

  if (fatalError == null) {
    try {
      if (!kDebugMode) {
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      }
    } catch (e) {
      debugPrint('Crashlytics setup falhou: $e');
    }

    try {
      await Hive.initFlutter();
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(OrderModelAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(ExpenseModelAdapter());
      }
      if (!Hive.isBoxOpen('orders_box')) {
        await Hive.openBox<OrderModel>('orders_box');
      }
      if (!Hive.isBoxOpen('expenses_box')) {
        await Hive.openBox<ExpenseModel>('expenses_box');
      }
    } catch (e) {
      fatalError = 'Erro Hive (armazenamento local): $e';
    }
  }

  if (fatalError == null) {
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (e) {
      fatalError = 'Erro SharedPreferences: $e';
    }
  }

  if (fatalError == null) {
    try {
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      );
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    } catch (e) {
      debugPrint('SystemChrome falhou: $e');
    }
  }

  if (fatalError != null) {
    // Mostra a mensagem de erro diretamente na tela — útil para diagnóstico
    runApp(_ErrorApp(error: fatalError));
    return;
  }

  runApp(
    ProviderScope(
      overrides: [
        // prefs é não-nulo aqui: fatalError seria não-nulo se prefs falhasse
        sharedPreferencesProvider.overrideWithValue(prefs!),
      ],
      child: const AppIasmyn(),
    ),
  );
}

/// Tela de diagnóstico — exibida quando qualquer passo do init falha.
/// Mostra o erro exato na tela do celular sem crashar silenciosamente.
class _ErrorApp extends StatelessWidget {
  final String error;
  const _ErrorApp({required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.redAccent, size: 64),
                const SizedBox(height: 24),
                const Text(
                  'Erro ao iniciar o app',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C2C2C),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    error,
                    style: const TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 13,
                      fontFamily: 'monospace',
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Tire um print desta tela e envie para o suporte.',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppIasmyn extends ConsumerWidget {
  const AppIasmyn({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final isDark = ref.watch(isDarkModeProvider);

    return MaterialApp.router(
      title: 'Iraê Doce Controle',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
