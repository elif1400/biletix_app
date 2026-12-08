import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase yapılandırma dosyası.
///
/// Firebase Console'dan (Proje Ayarları > Uygulamalarınız > Web) aldığınız
/// yapılandırma bilgilerini aşağıdaki [web] alanına yapıştırın veya terminalde
/// `flutterfire configure` komutunu çalıştırarak bu dosyayı otomatik oluşturun.
///
/// Detaylı kurulum adımları için proje kökündeki `FIREBASE_KURULUM.md` dosyasına bakın.
class DefaultFirebaseOptions {
  /// Firebase yapılandırmasının gerçek değerlerle doldurulup doldurulmadığını kontrol eder.
  static bool get isConfigured {
    return web.apiKey.isNotEmpty &&
        !web.apiKey.startsWith('YOUR_') &&
        web.projectId.isNotEmpty &&
        !web.projectId.startsWith('YOUR_');
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return web;
      case TargetPlatform.iOS:
        return web;
      case TargetPlatform.macOS:
        return web;
      case TargetPlatform.windows:
        return web;
      case TargetPlatform.linux:
        return web;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions bu platform için yapılandırılmadı.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB8UeNGOy-Euii28NjdtTVDEqMEYgJ_JhY',
    appId: '1:454096759299:web:439afac0de6f6be6133c36',
    messagingSenderId: '454096759299',
    projectId: 'biletixx-app',
    authDomain: 'biletixx-app.firebaseapp.com',
    storageBucket: 'biletixx-app.firebasestorage.app',
  );
}
