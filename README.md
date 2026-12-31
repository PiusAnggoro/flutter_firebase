# flutter_firebase — Squad up (co-op) CS2

Aplikasi Android berbasis **Flutter** yang terintegrasi dengan **Firebase** (**Firebase Core**, **Firebase Authentication**, **Firebase UI Auth**, dan **Cloud Firestore**) untuk mengelola informasi acara, konfirmasi kehadiran (RSVP) secara *real-time*, serta ruang diskusi/buku tamu antar pengguna.

---

## Fitur Utama

- **Autentikasi Pengguna (Email & Password)**
  - Registrasi akun baru, login, logout, reset kata sandi (*Forgot Password*), manajemen profil, dan pengiriman serta pengecekan ulang verifikasi email menggunakan `firebase_auth` dan `firebase_ui_auth`.
- **Penghitung Peserta Hadir Real-Time (Publik)**
  - Menampilkan jumlah peserta yang mengonfirmasi hadir secara langsung dari Cloud Firestore (dapat dilihat bahkan sebelum pengguna login).
- **Konfirmasi Kehadiran / RSVP (YES / NO)**
  - Pengguna yang sudah login dapat memilih kehadiran (`YES` / `NO`) yang tersinkronisasi dua arah dengan dokumen pribadinya di Cloud Firestore.
- **Diskusi / Buku Tamu Real-Time (*GuestBook*)**
  - Pengguna yang sudah login dapat mengirim pesan diskusi dan langsung melihat pesan terbaru dari seluruh pengguna secara *real-time*.
- **Navigasi & Manajemen State Reaktif**
  - Navigasi deklaratif berbasis `go_router` (`/`, `/sign-in`, `/sign-in/forgot-password`, `/profile`) dan manajemen state global menggunakan `provider` (`ChangeNotifier`).

---

## Teknologi & Konfigurasi Proyek

### Flutter & Dependensi Utama (`pubspec.yaml`)

| Komponen | Versi / Keterangan |
| :--- | :--- |
| Dart SDK | `^3.13.4` |
| `firebase_core` | `^5.3.0` |
| `firebase_auth` | `^7.2.0` |
| `firebase_ui_auth` | `^4.0.0` |
| `cloud_firestore` | `^7.3.0` |
| `provider` | `^6.1.6` |
| `go_router` | `^18.2.1` |

### Konfigurasi Android & Gradle (`android/`)

| Komponen | Nilai / Versi | Lokasi File |
| :--- | :--- | :--- |
| Application ID / Namespace | `id.piusanggoro.flutter_firebase` | `android/app/build.gradle.kts` |
| Android Gradle Plugin (AGP) | `9.1.0` | `android/settings.gradle.kts` |
| Gradle Wrapper | `9.3.1` | `android/gradle/wrapper/gradle-wrapper.properties` |
| Kotlin Gradle Plugin | `2.4.0` (JVM Target `17`) | `android/settings.gradle.kts`, `android/app/build.gradle.kts` |
| Google Services Plugin | `4.4.4` (`com.google.gms.google-services`) | `android/settings.gradle.kts`, `android/app/build.gradle.kts` |
| Java Compatibility | Java `17` | `android/app/build.gradle.kts` |
| Konfigurasi Firebase Android | `google-services.json` | `android/app/google-services.json` |

---

## Struktur Proyek

```text
flutter_firebase/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts          # Konfigurasi modul Android & plugin Google Services
│   │   └── google-services.json      # Kredensial native Firebase untuk Android
│   ├── gradle/wrapper/
│   │   └── gradle-wrapper.properties # Distribusi Gradle (9.3.1)
│   └── settings.gradle.kts           # Versi AGP (9.1.0), Kotlin, & Google Services
├── assets/
│   └── codelab.png                   # Banner utama halaman beranda
├── docs/
│   └── alur_firebase.png             # Diagram alur koneksi Firebase hingga tampil di layar
├── lib/
│   ├── firebase_options.dart         # [ALUR 1] Konfigurasi FirebaseOptions per platform
│   ├── main.dart                     # [ALUR 2] Entry point, Provider, & GoRouter
│   ├── app_state.dart                # [ALUR 3] Koneksi Firebase, stream real-time, & state
│   ├── guest_book_message.dart       # [ALUR 4] Model data pesan Firestore
│   ├── home_page.dart                # [ALUR 5] Layar utama (display layer)
│   ├── yes_no_selection.dart         # [ALUR 6B] UI konfirmasi kehadiran (RSVP)
│   ├── guest_book.dart               # [ALUR 6C] UI form & daftar diskusi real-time
│   └── src/
│       ├── authentication.dart       # [ALUR 6A] Tombol RSVP / Logout / Profile
│       └── widgets.dart              # [ALUR 6D] Komponen UI reusable
└── pubspec.yaml                      # Deklarasi dependensi & aset Flutter
```

---

## Alur Proses Koneksi Firebase hingga Tampil di Layar

Dokumentasi rinci per langkah juga tersedia langsung sebagai komentar di masing-masing file sumber (ditandai **ALUR 1** sampai **ALUR 6D**).

![Alur Proses Koneksi Firebase hingga Tampil di Layar](docs/alur_firebase.png)

### Rincian Tahapan

1. **ALUR 1 — Konfigurasi Koneksi Firebase (`lib/firebase_options.dart`)**
   - Menyimpan kredensial proyek Firebase (`apiKey`, `appId`, `projectId`) per platform (`android` & `ios`).
   - `DefaultFirebaseOptions.currentPlatform` memilih konfigurasi yang sesuai saat aplikasi dijalankan.
2. **ALUR 2 — Entry Point, Injeksi State, & Routing Autentikasi (`lib/main.dart`)**
   - `WidgetsFlutterBinding.ensureInitialized()` memastikan Flutter engine siap sebelum plugin native Firebase dipanggil.
   - `ChangeNotifierProvider` membuat `ApplicationState` (langsung memicu `init()`) dan menyediakannya ke seluruh widget tree.
   - `GoRouter` mengatur navigasi antar layar utama (`/`) dan layar autentikasi `firebase_ui_auth`:
     - `/sign-in` (`SignInScreen`): login/daftar, otomatis mengatur `displayName` dari prefix email untuk akun baru, dan mengirim email verifikasi bila belum terverifikasi.
     - `/sign-in/forgot-password` (`ForgotPasswordScreen`): reset kata sandi lewat email.
     - `/profile` (`ProfileScreen`): kelola akun, logout, dan tombol **Recheck Verification State** (`refreshLoggedInUser()`).
3. **ALUR 3 — Koneksi Firebase, Stream Real-Time, & Manajemen State (`lib/app_state.dart`)**
   - `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` menghubungkan aplikasi ke proyek Firebase.
   - `FirebaseUIAuth.configureProviders([EmailAuthProvider()])` mengaktifkan metode login Email & Password.
   - **Stream publik Firestore (`attendees`)**: memantau dokumen dengan `attending == true` untuk memperbarui jumlah peserta (`_attendees`).
   - **Listener `FirebaseAuth.instance.userChanges()`**:
     - **Saat login**: memperbarui `_loggedIn` & `_emailVerified`, lalu menyalakan stream koleksi `guestbook` (diurutkan `timestamp` terbaru) dan stream dokumen pribadi `attendees/{uid}`.
     - **Saat logout**: mereset state lokal dan membatalkan (`cancel()`) kedua `StreamSubscription` agar hemat resource dan aman.
   - **Operasi tulis & sinkronisasi**: setter `attending` (tulis ke `attendees/{uid}`), `addMessageToGuestBook` (tambah dokumen ke `guestbook`), dan `refreshLoggedInUser` (`currentUser.reload()`).
   - Setiap perubahan memanggil `notifyListeners()` agar UI otomatis diperbarui.
4. **ALUR 4 — Model Data Pesan Firestore (`lib/guest_book_message.dart`)**
   - Memetakan setiap dokumen dari koleksi `guestbook` (`name` dan `text`) menjadi objek `GuestBookMessage`.
5. **ALUR 5 — Lapisan Tampilan Utama (`lib/home_page.dart`)**
   - Menggunakan `Consumer<ApplicationState>` agar hanya bagian UI yang terdampak yang dirender ulang saat data Firebase berubah.
   - Menampilkan informasi acara, tombol autentikasi, jumlah peserta hadir secara *real-time*, serta menampilkan fitur **RSVP** dan **Discussion** secara kondisional saat `appState.loggedIn == true`.
6. **ALUR 6 — Komponen Fitur UI**
   - `lib/src/authentication.dart` (**6A**): Menampilkan tombol **RSVP** (ke `/sign-in`) atau **Logout** (`FirebaseAuth.instance.signOut()`) & **Profile** (ke `/profile`).
   - `lib/yes_no_selection.dart` (**6B**): Sinkronisasi dua arah tombol **YES / NO** dengan dokumen `attendees/{uid}`.
   - `lib/guest_book.dart` (**6C**): Form validasi & pengiriman pesan ke koleksi `guestbook` serta perenderan daftar pesan *real-time*.
   - `lib/src/widgets.dart` (**6D**): Komponen tampilan *reusable* (`Header`, `Paragraph`, `IconAndDetail`, `StyledButton`).

---

## Struktur Data Cloud Firestore

Aplikasi ini menggunakan dua koleksi di **Cloud Firestore**:

1. **Koleksi `attendees`** (ID dokumen = `uid` pengguna dari Firebase Auth)
   ```json
   {
     "attending": true
   }
   ```
2. **Koleksi `guestbook`** (ID dokumen dibuat otomatis oleh Firestore)
   ```json
   {
     "text": "Ayo mabar malam ini!",
     "timestamp": 1765800000000,
     "name": "nama_user",
     "userId": "firebase_auth_uid"
   }
   ```

### Contoh Aturan Keamanan (*Firestore Security Rules*)

Pastikan aturan keamanan di Firebase Console diaktifkan agar data tetap terlindungi:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Daftar peserta dapat dibaca publik untuk menghitung jumlah hadir,
    // namun setiap user hanya boleh menulis dokumen miliknya sendiri.
    match /attendees/{userId} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == userId;
    }

    // Buku tamu hanya dapat dibaca dan ditambahkan oleh user yang sudah login.
    match /guestbook/{entry} {
      allow read: if request.auth != null;
      allow create: if request.auth != null
        && request.resource.data.userId == request.auth.uid
        && request.resource.data.text is string
        && request.resource.data.name is string
        && request.resource.data.timestamp is int;
    }
  }
}
```

---

## Prasyarat & Cara Menjalankan Proyek

### Prasyarat

- **Flutter SDK** (kompatibel dengan Dart SDK `^3.13.4`)
- **Android Studio** dengan **Android SDK** & **JDK 17+**
- Perangkat Android fisik (USB Debugging aktif) atau **Android Emulator**
- Proyek Firebase di [Firebase Console](https://console.firebase.google.com/) dengan layanan berikut diaktifkan:
  - **Authentication** -> Sign-in method **Email/Password**
  - **Cloud Firestore** (buat database & atur Security Rules)

### Langkah Menjalankan

1. **Pasang dependensi Flutter:**
   ```bash
   flutter pub get
   ```
2. *(Opsional jika menghubungkan ke proyek Firebase milik sendiri)* **Konfigurasi ulang FlutterFire:**
   - Pastikan aplikasi Android pada Firebase Console menggunakan package name `id.piusanggoro.flutter_firebase`.
   - Unduh `google-services.json` ke `android/app/google-services.json` atau jalankan:
     ```bash
     flutterfire configure
     ```
3. **Jalankan analisis kode untuk memastikan tidak ada masalah:**
   ```bash
   flutter analyze
   ```
4. **Jalankan aplikasi di Android Emulator / perangkat:**
   ```bash
   flutter run
   ```
5. **Build APK Android (opsional):**
   ```bash
   flutter build apk --debug
   ```

---

## Catatan Pengembangan Lanjutan

- **Release Signing Android:** Saat ini `buildTypes.release` di `android/app/build.gradle.kts` masih menggunakan debug signing config. Konfigurasikan *keystore* produksi sebelum merilis aplikasi ke Google Play Store.
- **Pengelolaan Kredensial:** Jika repositori bersifat publik, pastikan *Firebase Security Rules* dan pembatasan API Key di Google Cloud Console sudah dikonfigurasi dengan benar.
