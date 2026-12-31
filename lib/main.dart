// =============================================================================
// ALUR 2: ENTRY POINT APLIKASI, INJEKSI STATE FIREBASE, & ROUTING AUTENTIKASI
// =============================================================================
// Alur eksekusi dari start aplikasi sampai tampil di layar:
// 1. `main()` menginisialisasi binding Flutter agar plugin native Firebase siap.
// 2. `ChangeNotifierProvider` membuat instance `ApplicationState` (otomatis
//    menjalankan `init()` untuk koneksi ke Firebase Core, Auth, & Firestore)
//    dan menyebarkan state tersebut ke seluruh widget tree.
// 3. `App` menjalankan `MaterialApp.router` dengan `_router` (`GoRouter`) yang
//    mengatur navigasi antara:
//    - `/`                         -> `HomePage` (halaman utama/display)
//    - `/sign-in`                  -> `SignInScreen` (login/daftar Firebase Auth)
//    - `/sign-in/forgot-password`  -> `ForgotPasswordScreen` (reset password)
//    - `/profile`                  -> `ProfileScreen` (kelola akun & logout)

import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'home_page.dart';

void main() {
  // Langkah 2.1: Pastikan Flutter engine & platform channel sudah terinisialisasi
  // sebelum plugin native Firebase (Core, Auth, Firestore) dipanggil.
  WidgetsFlutterBinding.ensureInitialized();

  // Langkah 2.2: Bungkus root widget (`App`) dengan `ChangeNotifierProvider`.
  // Saat `ApplicationState()` dibuat, konstruktor langsung memanggil `init()`
  // untuk menghubungkan aplikasi ke Firebase dan menyalakan stream data real-time.
  runApp(
    ChangeNotifierProvider(
      create: (context) => ApplicationState(),
      builder: ((context, child) => const App()),
    ),
  );
}

/// Konfigurasi navigasi aplikasi (`GoRouter`) yang menghubungkan layar utama
/// dengan fitur autentikasi bawaan dari paket `firebase_ui_auth`.
final _router = GoRouter(
  routes: [
    // Rute utama ('/'): Menampilkan `HomePage` yang mengonsumsi data dari Firebase.
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
      routes: [
        // Rute '/sign-in': Fitur Login & Registrasi menggunakan Firebase Auth UI.
        // Provider yang tersedia (Email/Password) sudah didaftarkan di `ApplicationState.init()`.
        GoRoute(
          path: 'sign-in',
          builder: (context, state) {
            return SignInScreen(
              actions: [
                // Aksi ketika user menekan "Forgot Password":
                // meneruskan alamat email (jika sudah diketik) ke halaman reset password.
                ForgotPasswordAction(((context, email) {
                  final uri = Uri(
                    path: '/sign-in/forgot-password',
                    queryParameters: <String, String?>{'email': email},
                  );
                  context.push(uri.toString());
                })),
                // Aksi ketika proses autentikasi ke server Firebase Auth berhasil
                // (baik login user lama `SignedIn` maupun pendaftaran baru `UserCreated`).
                AuthStateChangeAction(((context, state) {
                  final user = switch (state) {
                    SignedIn state => state.user,
                    UserCreated state => state.credential.user,
                    _ => null,
                  };
                  if (user == null) {
                    return;
                  }
                  // Untuk akun baru, atur nama tampilan (`displayName`) secara default
                  // dari bagian depan email (sebelum '@') agar muncul di pesan GuestBook.
                  if (state is UserCreated) {
                    user.updateDisplayName(user.email!.split('@')[0]);
                  }
                  // Jika email user belum terverifikasi, kirim email verifikasi melalui
                  // Firebase Auth dan beri notifikasi SnackBar ke layar.
                  if (!user.emailVerified) {
                    user.sendEmailVerification();
                    const snackBar = SnackBar(
                      content: Text(
                        'Please check your email to verify your email address',
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(snackBar);
                  }
                  // Kembali ke halaman utama ('/'). Sementara itu, listener
                  // `FirebaseAuth.instance.userChanges()` di `ApplicationState` otomatis
                  // memperbarui UI `HomePage` menjadi mode logged-in.
                  context.pushReplacement('/');
                })),
              ],
            );
          },
          routes: [
            // Rute '/sign-in/forgot-password': Fitur reset kata sandi via email Firebase Auth.
            GoRoute(
              path: 'forgot-password',
              builder: (context, state) {
                final arguments = state.uri.queryParameters;
                return ForgotPasswordScreen(
                  email: arguments['email'],
                  headerMaxExtent: 200,
                );
              },
            ),
          ],
        ),
        // Rute '/profile': Halaman profil akun Firebase user yang sedang login
        // (mengubah nama, menghapus akun, logout, dan cek ulang verifikasi email).
        GoRoute(
          path: 'profile',
          builder: (context, state) {
            // Menggunakan `Consumer<ApplicationState>` agar layar profil otomatis
            // dirender ulang ketika status `appState.emailVerified` berubah.
            return Consumer<ApplicationState>(
              builder: (context, appState, _) => ProfileScreen(
                // `ValueKey` memaksa widget diperbarui saat status verifikasi email berubah.
                key: ValueKey(appState.emailVerified),
                providers: const [],
                actions: [
                  // Aksi ketika user melakukan sign out dari layar profil:
                  // arahkan kembali ke halaman utama ('/').
                  SignedOutAction(((context) {
                    context.pushReplacement('/');
                  })),
                ],
                children: [
                  // Tombol tambahan untuk memeriksa ulang status verifikasi email
                  // ke server Firebase Auth (hanya tampil jika email belum terverifikasi).
                  Visibility(
                    visible: !appState.emailVerified,
                    child: OutlinedButton(
                      child: const Text('Recheck Verification State'),
                      onPressed: () {
                        appState.refreshLoggedInUser();
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    ),
  ],
);

/// Root widget aplikasi yang memasang tema Material 3 dan konfigurasi `_router`
/// untuk mulai menampilkan antarmuka pada layar perangkat.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Squad up',
      theme: ThemeData(
        buttonTheme: Theme.of(
          context,
        ).buttonTheme.copyWith(highlightColor: Colors.orange),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orangeAccent),
        useMaterial3: true,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      routerConfig: _router,
    );
  }
}
