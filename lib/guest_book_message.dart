// =============================================================================
// ALUR 4: MODEL DATA PESAN DISKUSI DARI CLOUD FIRESTORE
// =============================================================================
// Setiap dokumen yang diterima dari stream koleksi `guestbook` di
// `ApplicationState.init()` (`lib/app_state.dart`) dipetakan ke objek
// `GuestBookMessage` ini sebelum dikirim ke widget `GuestBook`
// (`lib/guest_book.dart`) untuk ditampilkan di layar.

/// Model data satu entri pesan diskusi dari koleksi `guestbook` di Firestore.
class GuestBookMessage {
  GuestBookMessage({required this.name, required this.message});

  /// Nama pengirim pesan (berasal dari field `name` dokumen Firestore / `displayName` Firebase Auth).
  final String name;

  /// Isi pesan diskusi (berasal dari field `text` dokumen Firestore).
  final String message;
}
