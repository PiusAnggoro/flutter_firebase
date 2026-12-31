// =============================================================================
// ALUR 6B: KOMPONEN UI FITUR KONFIRMASI KEHADIRAN (RSVP)
// =============================================================================
// Alur sinkronisasi dua arah dengan Cloud Firestore:
// 1. Baca (Firestore -> Layar): `state` berasal dari dokumen `attendees/{uid}`
//    yang dipantau real-time oleh `ApplicationState`. Gaya tombol di layar
//    menyesuaikan status tersebut (`yes`, `no`, atau `unknown`).
// 2. Tulis (Layar -> Firestore): Saat user menekan tombol YES atau NO, callback
//    `onSelection` dipanggil -> memicu setter `appState.attending` -> menyimpan
//    data ke Firestore -> stream otomatis memperbarui tampilan tombol & jumlah
//    peserta hadir di `HomePage`.

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'src/widgets.dart';

/// Menampilkan pilihan tombol YES / NO untuk mengonfirmasi kehadiran user.
class YesNoSelection extends StatelessWidget {
  const YesNoSelection({
    super.key,
    required this.state,
    required this.onSelection,
  });

  /// Status kehadiran user saat ini dari Cloud Firestore (`ApplicationState.attending`).
  final Attending state;

  /// Callback saat user memilih YES/NO untuk disimpan ke Firestore.
  final void Function(Attending selection) onSelection;

  @override
  Widget build(BuildContext context) {
    // Sesuaikan sorotan visual tombol berdasarkan status kehadiran di Firestore:
    // - `Attending.yes`: tombol YES disorot dengan `FilledButton`.
    // - `Attending.no`: tombol NO disorot dengan `FilledButton`.
    // - `Attending.unknown` (belum memilih): keduanya memakai `StyledButton`.
    switch (state) {
      case Attending.yes:
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              FilledButton(
                onPressed: () => onSelection(Attending.yes),
                child: const Text('YES'),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => onSelection(Attending.no),
                child: const Text('NO'),
              ),
            ],
          ),
        );
      case Attending.no:
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              TextButton(
                onPressed: () => onSelection(Attending.yes),
                child: const Text('YES'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => onSelection(Attending.no),
                child: const Text('NO'),
              ),
            ],
          ),
        );
      default:
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              StyledButton(
                onPressed: () => onSelection(Attending.yes),
                child: const Text('YES'),
              ),
              const SizedBox(width: 8),
              StyledButton(
                onPressed: () => onSelection(Attending.no),
                child: const Text('NO'),
              ),
            ],
          ),
        );
    }
  }
}
