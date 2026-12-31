// =============================================================================
// ALUR 6D: KOMPONEN UI REUSABLE UNTUK LAPISAN TAMPILAN (DISPLAY)
// =============================================================================
// Kumpulan widget antarmuka dasar yang digunakan oleh `HomePage`, `AuthFunc`,
// `YesNoSelection`, dan `GuestBook` untuk menampilkan data dari `ApplicationState`
// (tanggal acara, jumlah peserta, pesan Firestore, dan tombol aksi) ke layar.

import 'package:flutter/material.dart';

/// Menampilkan teks judul bagian (misalnya "What we'll be doing" & "Discussion").
class Header extends StatelessWidget {
  const Header(this.heading, {super.key});
  final String heading;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8.0),
    child: Text(heading, style: const TextStyle(fontSize: 24)),
  );
}

/// Menampilkan teks paragraf (digunakan untuk call-to-action, jumlah peserta
/// real-time dari Firestore, dan setiap pesan di `GuestBook`).
class Paragraph extends StatelessWidget {
  const Paragraph(this.content, {super.key});
  final String content;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Text(content, style: const TextStyle(fontSize: 18)),
  );
}

/// Menampilkan baris ikon beserta keterangan detail acara (tanggal & lokasi).
class IconAndDetail extends StatelessWidget {
  const IconAndDetail(this.icon, this.detail, {super.key});
  final IconData icon;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8.0),
    child: Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Text(detail, style: const TextStyle(fontSize: 18)),
      ],
    ),
  );
}

/// Tombol `OutlinedButton` bergaya seragam untuk aksi autentikasi, RSVP, dan kirim pesan.
class StyledButton extends StatelessWidget {
  const StyledButton({required this.child, required this.onPressed, super.key});
  final Widget child;
  final void Function() onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      side: const BorderSide(color: Colors.deepPurple),
    ),
    onPressed: onPressed,
    child: child,
  );
}
