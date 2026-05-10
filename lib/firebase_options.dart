// Este arquivo é gerado pelo comando: flutterfire configure
// Execute: dart pub global activate flutterfire_cli && flutterfire configure
// Após configurar seu projeto Firebase, este arquivo será gerado automaticamente.
// NÃO commite credenciais reais no controle de versão.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ============================================================
  // SUBSTITUA PELOS VALORES DO SEU PROJETO FIREBASE
  // Execute: flutterfire configure
  // ============================================================

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBtUG5DTlkXZKXhpNn9pnKHBLV93e2uAls',
    appId: '1:551473258810:android:3a5814d425752e3115b003',
    messagingSenderId: '551473258810',
    projectId: 'brigadeiro-4a152',
    storageBucket: 'brigadeiro-4a152.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.seudominio.appiasmyn',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAUDmg10sSpWuyggSvZ2u4c6h_n8yA_gNE',
    appId: '1:551473258810:web:a15b4714e5adbf2415b003',
    messagingSenderId: '551473258810',
    projectId: 'brigadeiro-4a152',
    authDomain: 'brigadeiro-4a152.firebaseapp.com',
    storageBucket: 'brigadeiro-4a152.firebasestorage.app',
    measurementId: 'G-Z7LXWXH4H8',
  );

}