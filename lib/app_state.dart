// =============================================================================
// ALUR 3: PUSAT KONEKSI FIREBASE, STREAM REAL-TIME, & MANAJEMEN STATE
// =============================================================================
// `ApplicationState` berperan sebagai jembatan utama antara layanan Firebase
// (Firebase Core, Firebase Authentication, dan Cloud Firestore) dengan lapisan
// tampilan UI Flutter (`HomePage`, `ProfileScreen`, `YesNoSelection`, `GuestBook`).
//
// Ringkasan alur data di kelas ini:
// 1. Inisialisasi koneksi ke Firebase (`Firebase.initializeApp`).
// 2. Pendaftaran metode login (`EmailAuthProvider`) untuk Firebase UI Auth.
// 3. Berlangganan stream Cloud Firestore publik untuk menghitung jumlah peserta
//    hadir (`attendees`) secara real-time.
// 4. Mendengarkan perubahan status autentikasi user (`FirebaseAuth.userChanges`):
//    - Jika login: aktifkan stream pesan diskusi (`guestbook`) & stream status
//      kehadiran pribadi (`attendees/{uid}`).
//    - Jika logout: bersihkan data lokal & hentikan (`cancel`) stream Firestore.
// 5. Menyediakan operasi tulis ke Firestore (`set attending` & `addMessageToGuestBook`)
//    serta `refreshLoggedInUser()` untuk sinkronisasi verifikasi email.
// 6. Setiap perubahan data memanggil `notifyListeners()` agar semua widget
//    `Consumer<ApplicationState>` otomatis me-render ulang tampilan di layar.

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'
    hide EmailAuthProvider, PhoneAuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'guest_book_message.dart';

/// Status konfirmasi kehadiran (RSVP) user yang disimpan di Cloud Firestore.
enum Attending { yes, no, unknown }

/// State global aplikasi berbasis [ChangeNotifier] yang mengelola koneksi,
/// autentikasi, dan sinkronisasi data real-time dengan Firebase.
class ApplicationState extends ChangeNotifier {
  /// Saat instance dibuat oleh `ChangeNotifierProvider` di `lib/main.dart`,
  /// langsung memulai proses koneksi dan konfigurasi Firebase via [init].
  ApplicationState() {
    init();
  }

  // --- State Autentikasi (Firebase Authentication) ---
  bool _loggedIn = false;

  /// Menandakan apakah saat ini ada user yang sedang login di Firebase Auth.
  bool get loggedIn => _loggedIn;

  bool _emailVerified = false;

  /// Menandakan apakah alamat email user yang sedang login sudah terverifikasi.
  bool get emailVerified => _emailVerified;

  // --- State Data Real-Time (Cloud Firestore) ---
  /// Langganan stream untuk koleksi `guestbook` (hanya aktif saat user login).
  StreamSubscription<QuerySnapshot>? _guestBookSubscription;
  List<GuestBookMessage> _guestBookMessages = [];

  /// Daftar pesan diskusi terbaru dari koleksi `guestbook` untuk ditampilkan di `GuestBook`.
  List<GuestBookMessage> get guestBookMessages => _guestBookMessages;

  int _attendees = 0;

  /// Total jumlah peserta yang mengonfirmasi hadir (`attending == true`) dari koleksi `attendees`.
  int get attendees => _attendees;

  // --- Konfigurasi Nilai Default Konten Acara ---
  static Map<String, dynamic> defaultValues = <String, dynamic>{
    'event_date': 'December 28, 2026',
    'enable_free_swag': false,
    'call_to_action': 'Let\'s play together tonight!',
  };

  final bool _enableFreeSwag = defaultValues['enable_free_swag'] as bool;
  bool get enableFreeSwag => _enableFreeSwag;

  final String _eventDate = defaultValues['event_date'] as String;
  String get eventDate => _eventDate;
  final String _callToAction = defaultValues['call_to_action'] as String;
  String get callToAction => _callToAction;

  // --- State Kehadiran Pribadi User (Cloud Firestore) ---
  Attending _attending = Attending.unknown;

  /// Langganan stream untuk dokumen kehadiran pribadi `attendees/{uid}`.
  StreamSubscription<DocumentSnapshot>? _attendingSubscription;

  /// Status kehadiran user saat ini yang menentukan tampilan tombol di `YesNoSelection`.
  Attending get attending => _attending;

  /// FITUR TULIS DATA RSVP KE CLOUD FIRESTORE:
  /// Dipanggil saat user menekan tombol YES/NO di `YesNoSelection`.
  /// Menyimpan field `attending` (`true`/`false`) ke dokumen `attendees/{uid}`.
  /// Perubahan di Firestore ini otomatis memicu stream `_attendees` dan
  /// `_attendingSubscription` di bawah sehingga tampilan layar langsung terbarui.
  set attending(Attending attending) {
    final userDoc = FirebaseFirestore.instance
        .collection('attendees')
        .doc(FirebaseAuth.instance.currentUser!.uid);
    if (attending == Attending.yes) {
      userDoc.set(<String, dynamic>{'attending': true});
    } else {
      userDoc.set(<String, dynamic>{'attending': false});
    }
  }

  /// Menginisialisasi koneksi Firebase dan menyalakan seluruh listener real-time
  /// (Firebase Auth dan Cloud Firestore).
  Future<void> init() async {
    // Langkah 3.1: Hubungkan aplikasi Flutter ke proyek Firebase menggunakan
    // konfigurasi platform dari `lib/firebase_options.dart`.
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Langkah 3.2: Daftarkan provider autentikasi Email & Password yang akan
    // ditampilkan pada layar `SignInScreen` (`firebase_ui_auth`).
    FirebaseUIAuth.configureProviders([EmailAuthProvider()]);

    // Langkah 3.3 (Fitur Firestore Publik - Real-Time Counter):
    // Dengarkan perubahan dokumen di koleksi `attendees` yang bernilai
    // `attending == true`. Stream ini berjalan bahkan sebelum user login,
    // sehingga jumlah peserta langsung tampil di `HomePage`.
    FirebaseFirestore.instance
        .collection('attendees')
        .where('attending', isEqualTo: true)
        .snapshots()
        .listen((snapshot) {
          _attendees = snapshot.docs.length;
          // Beri tahu UI (`HomePage`) agar memperbarui teks jumlah peserta.
          notifyListeners();
        });

    // Langkah 3.4 (Fitur Firebase Authentication - Listener Status User):
    // `userChanges()` memantau peristiwa login, logout, update profil, dan
    // perubahan status verifikasi email (misalnya setelah `reload()`).
    FirebaseAuth.instance.userChanges().listen((user) {
      if (user != null) {
        // User berhasil login: perbarui state autentikasi lokal.
        _loggedIn = true;
        _emailVerified = user.emailVerified;

        // Langkah 3.5a (Fitur Firestore Diskusi / Buku Tamu Real-Time):
        // Mulai berlangganan koleksi `guestbook` yang diurutkan dari pesan
        // terbaru (`timestamp` descending). Setiap ada pesan baru dari user
        // mana pun, snapshot baru diterima dan langsung dipetakan ke model
        // `GuestBookMessage` untuk ditampilkan di layar oleh widget `GuestBook`.
        _guestBookSubscription = FirebaseFirestore.instance
            .collection('guestbook')
            .orderBy('timestamp', descending: true)
            .snapshots()
            .listen((snapshot) {
              _guestBookMessages = [];
              for (final document in snapshot.docs) {
                _guestBookMessages.add(
                  GuestBookMessage(
                    name: document.data()['name'] as String,
                    message: document.data()['text'] as String,
                  ),
                );
              }
              // Picu render ulang daftar pesan di `GuestBook`.
              notifyListeners();
            });

        // Langkah 3.5b (Fitur Firestore Status RSVP Pribadi Real-Time):
        // Dengarkan dokumen `attendees/{uid}` milik user saat ini agar tombol
        // YES/NO pada widget `YesNoSelection` selalu sinkron dengan database.
        _attendingSubscription = FirebaseFirestore.instance
            .collection('attendees')
            .doc(user.uid)
            .snapshots()
            .listen((snapshot) {
              if (snapshot.data() != null) {
                if (snapshot.data()!['attending'] as bool) {
                  _attending = Attending.yes;
                } else {
                  _attending = Attending.no;
                }
              } else {
                _attending = Attending.unknown;
              }
              // Picu render ulang tampilan tombol di `YesNoSelection`.
              notifyListeners();
            });
      } else {
        // User logout / belum login: reset state autentikasi & bersihkan data
        // privat, lalu hentikan stream Firestore agar hemat resource & aman.
        _loggedIn = false;
        _emailVerified = false;
        _guestBookMessages = [];
        _guestBookSubscription?.cancel();
        _attendingSubscription?.cancel();
      }
      // Picu render ulang seluruh widget `Consumer<ApplicationState>` di layar
      // (misalnya menyembunyikan/menampilkan tombol Profile, RSVP, & GuestBook).
      notifyListeners();
    });
  }

  /// FITUR SINKRONISASI ULANG PROFIL USER (VERIFIKASI EMAIL):
  /// Dipanggil dari tombol "Recheck Verification State" di `ProfileScreen`
  /// (`lib/main.dart`). Meminta data akun terbaru dari server Firebase Auth;
  /// jika `emailVerified` berubah menjadi `true`, stream `userChanges()` akan
  /// otomatis terpanggil dan memperbarui UI.
  Future<void> refreshLoggedInUser() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return;
    }

    await currentUser.reload();
  }

  /// FITUR KIRIM PESAN DISKUSI KE CLOUD FIRESTORE:
  /// Dipanggil oleh widget `GuestBook` saat user menekan tombol SEND.
  /// Menambahkan dokumen baru berisi isi pesan, waktu (`timestamp`), nama,
  /// dan `userId` ke koleksi `guestbook`. Begitu tersimpan, `_guestBookSubscription`
  /// langsung menerima data terbaru dan menampilkannya ke layar secara real-time.
  Future<DocumentReference> addMessageToGuestBook(String message) {
    if (!_loggedIn) {
      throw Exception('Must be logged in');
    }

    return FirebaseFirestore.instance
        .collection('guestbook')
        .add(<String, dynamic>{
          'text': message,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'name': FirebaseAuth.instance.currentUser!.displayName,
          'userId': FirebaseAuth.instance.currentUser!.uid,
        });
  }
}
