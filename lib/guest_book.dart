// =============================================================================
// ALUR 6C: KOMPONEN UI FITUR DISKUSI / BUKU TAMU REAL-TIME (CLOUD FIRESTORE)
// =============================================================================
// Widget ini menangani dua arah alur data untuk fitur diskusi di `HomePage`:
// 1. Input -> Firestore: User mengetik pesan di `TextFormField` dan menekan
//    tombol SEND -> form divalidasi -> memanggil `widget.addMessage(...)`
//    (`ApplicationState.addMessageToGuestBook`) untuk menulis dokumen baru ke
//    koleksi `guestbook` di Cloud Firestore.
// 2. Firestore -> Layar: Daftar `widget.messages` berasal dari stream real-time
//    koleksi `guestbook` di `ApplicationState`, lalu dirender menjadi barisan
//    widget `Paragraph` (`Nama: Pesan`) di bawah kolom input.

import 'dart:async';

import 'package:flutter/material.dart';

import 'guest_book_message.dart';
import 'src/widgets.dart';

/// Menampilkan form input pesan baru dan daftar pesan diskusi secara real-time.
class GuestBook extends StatefulWidget {
  const GuestBook({
    super.key,
    required this.addMessage,
    required this.messages,
  });

  /// Callback pengirim pesan ke Cloud Firestore (`ApplicationState.addMessageToGuestBook`).
  final FutureOr<void> Function(String message) addMessage;

  /// Daftar pesan real-time dari koleksi `guestbook` (`ApplicationState.guestBookMessages`).
  final List<GuestBookMessage> messages;

  @override
  State<GuestBook> createState() => _GuestBookState();
}

class _GuestBookState extends State<GuestBook> {
  final _formKey = GlobalKey<FormState>(debugLabel: '_GuestBookState');
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bagian 1: Form input & tombol kirim pesan ke Cloud Firestore.
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Leave a message',
                    ),
                    // Validasi agar pesan kosong tidak dikirim ke Firestore.
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter your message to continue';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                StyledButton(
                  // Ketika tombol SEND ditekan: validasi input, kirim ke
                  // Firestore lewat `widget.addMessage`, lalu kosongkan field.
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await widget.addMessage(_controller.text);
                      _controller.clear();
                    }
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.send),
                      SizedBox(width: 4),
                      Text('SEND'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Bagian 2: Render setiap pesan dari stream Firestore ke layar.
        for (var message in widget.messages)
          Paragraph('${message.name}: ${message.message}'),
        const SizedBox(height: 32),
      ],
    );
  }

  @override
  void dispose() {
    // Bebaskan resource `TextEditingController` saat widget dilepas dari layar.
    _controller.dispose();
    super.dispose();
  }
}
