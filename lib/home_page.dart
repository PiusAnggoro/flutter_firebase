// =============================================================================
// ALUR 5: LAPISAN TAMPILAN UTAMA (DISPLAY LAYER)
// =============================================================================
// `HomePage` adalah layar utama pada rute `/` yang menerjemahkan state dari
// `ApplicationState` (`lib/app_state.dart`) menjadi antarmuka visual di layar.
//
// Cara kerja sinkronisasi Firebase -> Layar di file ini:
// - Widget `Consumer<ApplicationState>` mendengarkan `notifyListeners()` dari
//   `ApplicationState`.
// - Setiap kali ada event baru dari Firebase Auth (login/logout) atau Cloud
//   Firestore (jumlah peserta berubah, pilihan RSVP berubah, pesan baru masuk),
//   hanya bagian `Consumer` terkait yang otomatis dirender ulang di layar.

import 'package:firebase_auth/firebase_auth.dart'
    hide EmailAuthProvider, PhoneAuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'guest_book.dart';
import 'src/authentication.dart';
import 'src/widgets.dart';
import 'yes_no_selection.dart';

/// Halaman utama aplikasi yang menampilkan informasi acara, kontrol autentikasi,
/// jumlah peserta real-time, serta fitur RSVP dan diskusi (saat user sudah login).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Squad up (co-op) CS2')),
      body: ListView(
        children: <Widget>[
          // Banner utama acara dari aset lokal.
          Image.asset('assets/codelab.png'),
          const SizedBox(height: 8),

          // Menampilkan tanggal acara dari state `ApplicationState`.
          Consumer<ApplicationState>(
            builder: (context, appState, _) =>
                IconAndDetail(Icons.calendar_today, appState.eventDate),
          ),
          const IconAndDetail(Icons.location_city, 'Yogyakarta'),

          // Langkah 5.1 (Display Fitur Autentikasi):
          // Menampilkan tombol RSVP (jika belum login) atau Logout & Profile
          // (jika sudah login). Aksi logout memanggil `FirebaseAuth.instance.signOut()`,
          // yang otomatis memicu stream `userChanges()` di `ApplicationState`.
          Consumer<ApplicationState>(
            builder: (context, appState, _) => AuthFunc(
              loggedIn: appState.loggedIn,
              signOut: () {
                FirebaseAuth.instance.signOut();
              },
              enableFreeSwag: appState.enableFreeSwag,
            ),
          ),

          const Divider(
            height: 8,
            thickness: 2,
            indent: 8,
            endIndent: 8,
            color: Colors.grey,
          ),
          const Header("What we'll be doing"),
          Consumer<ApplicationState>(
            builder: (context, appState, _) => Paragraph(appState.callToAction),
          ),

          // Langkah 5.2 (Display Data Real-Time Cloud Firestore):
          // Bagian ini otomatis diperbarui setiap kali stream `attendees`,
          // `userChanges()`, atau `guestbook` di `ApplicationState` berubah.
          Consumer<ApplicationState>(
            builder: (context, appState, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Menampilkan total peserta hadir secara real-time dari koleksi
                // Firestore `attendees` (tampil untuk semua user, termasuk sebelum login).
                switch (appState.attendees) {
                  1 => const Paragraph('1 person going'),
                  >= 2 => Paragraph('${appState.attendees} people going'),
                  _ => const Paragraph('No one going'),
                },

                // Fitur interaktif di bawah ini hanya ditampilkan di layar
                // apabila user sudah terautentikasi (`appState.loggedIn == true`).
                if (appState.loggedIn) ...[
                  // Langkah 5.3 (Display & Aksi Fitur RSVP):
                  // Menampilkan status kehadiran user (`appState.attending`) dari
                  // Firestore dan meneruskan pilihan baru ke setter `appState.attending`.
                  YesNoSelection(
                    state: appState.attending,
                    onSelection: (attending) => appState.attending = attending,
                  ),
                  const Divider(
                    height: 8,
                    thickness: 2,
                    indent: 8,
                    endIndent: 8,
                    color: Colors.grey,
                  ),
                  const Header('Discussion'),
                  // Langkah 5.4 (Display & Aksi Fitur Diskusi / Buku Tamu):
                  // Menampilkan daftar pesan real-time (`appState.guestBookMessages`)
                  // dari koleksi `guestbook` serta menyediakan form pengiriman pesan baru.
                  GuestBook(
                    messages: appState.guestBookMessages,
                    addMessage: (message) =>
                        appState.addMessageToGuestBook(message),

                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
