// =============================================================================
// ALUR 1: KONFIGURASI KONEKSI FIREBASE PER PLATFORM
// =============================================================================
// File ini menyimpan kredensial proyek Firebase untuk masing-masing platform
// (Android & iOS). Konfigurasi ini dipanggil pada tahap awal inisialisasi di
// `ApplicationState.init()` (`lib/app_state.dart`) melalui
// `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`
// agar aplikasi dapat terhubung ke proyek Firebase yang tepat.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

/// Menyediakan konfigurasi [FirebaseOptions] sesuai platform yang sedang berjalan.
class DefaultFirebaseOptions {
  /// Memilih kredensial Firebase secara otomatis berdasarkan platform perangkat
  /// saat aplikasi dijalankan (`Android` atau `iOS`).
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  /// Kredensial proyek Firebase untuk aplikasi Android
  /// (terhubung dengan konfigurasi `android/app/google-services.json`).
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: '---',
    appId: '---',
    messagingSenderId: '',
    projectId: '---',
  );

  /// Kredensial proyek Firebase untuk aplikasi iOS.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: '---',
    appId: '---',
    messagingSenderId: '',
    projectId: '---',
  );
}
