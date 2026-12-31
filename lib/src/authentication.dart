// =============================================================================
// ALUR 6A: KOMPONEN UI KONTROL AUTENTIKASI DI HALAMAN UTAMA
// =============================================================================
// Widget ini ditampilkan di `HomePage` dan berfungsi sebagai pintu masuk user
// menuju fitur Firebase Authentication:
// - Saat belum login (`loggedIn == false`): menampilkan tombol 'RSVP' untuk
//   membuka rute `/sign-in` (`SignInScreen` dari `firebase_ui_auth`).
// - Saat sudah login (`loggedIn == true`): menampilkan tombol 'Logout'
//   (memanggil `FirebaseAuth.instance.signOut()`) dan tombol 'Profile' untuk
//   membuka rute `/profile` (`ProfileScreen`).

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'widgets.dart';

/// Barisan tombol kontrol autentikasi yang tampil dinamis mengikuti state
/// `ApplicationState.loggedIn` dari Firebase Auth.
class AuthFunc extends StatelessWidget {
  const AuthFunc({
    super.key,
    required this.loggedIn,
    required this.signOut,
    this.enableFreeSwag = false,
  });

  /// Status login saat ini yang diterima dari `ApplicationState.loggedIn`.
  final bool loggedIn;

  /// Callback logout yang memanggil `FirebaseAuth.instance.signOut()` di `HomePage`.
  final void Function() signOut;

  /// Flag opsional untuk menampilkan tombol bonus ('Free swag!').
  final bool enableFreeSwag;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Tombol utama: mengarahkan ke halaman login `/sign-in` jika belum login,
        // atau menjalankan proses `signOut()` jika sudah login.
        Padding(
          padding: const EdgeInsets.only(left: 24, bottom: 8),
          child: StyledButton(
            onPressed: () {
              !loggedIn ? context.push('/sign-in') : signOut();
            },
            child: !loggedIn ? const Text('RSVP') : const Text('Logout'),
          ),
        ),
        // Tombol Profile: hanya muncul di layar saat user sudah login untuk
        // membuka `ProfileScreen` pada rute `/profile`.
        Visibility(
          visible: loggedIn,
          child: Padding(
            padding: const EdgeInsets.only(left: 24, bottom: 8),
            child: StyledButton(
              onPressed: () {
                context.push('/profile');
              },
              child: const Text('Profile'),
            ),
          ),
        ),
        // Tombol opsional yang dikendalikan oleh flag `enableFreeSwag`.
        Visibility(
          visible: enableFreeSwag,
          child: Padding(
            padding: const EdgeInsets.only(left: 24, bottom: 8),
            child: StyledButton(
              onPressed: () {
                throw Exception('free swag unimplemented');
              },
              child: const Text('Free swag!'),
            ),
          ),
        ),
      ],
    );
  }
}
