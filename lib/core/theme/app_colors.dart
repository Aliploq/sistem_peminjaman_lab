import 'package:flutter/material.dart';

/// Palet warna resmi SILAB UIM Yogyakarta.
/// Diambil dari logo kampus (teal & kuning) dan referensi tema
/// (background gradient teal->hijau, tombol pill kuning berbingkai hitam).
class AppColors {
  AppColors._();

  // Warna utama dari logo
  static const Color primaryTeal = Color(0xFF098F96);
  static const Color primaryTealDark = Color(0xFF076B70);

  // Warna aksen kuning
  static const Color accentYellow = Color(0xFFFED219);
  static const Color buttonYellow = Color(0xFFFFEB00);

  // Gradient background (teal -> hijau, seperti referensi)
  static const List<Color> backgroundGradient = [
    Color(0xFF19BAB3),
    Color(0xFF23C4A7),
  ];

  // Netral
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color greyText = Color(0xFF4A4A4A);

  // Status peminjaman & lab
  static const Color statusTersedia = Color(0xFF2ECC71);   // hijau
  static const Color statusDigunakan = Color(0xFFE74C3C);  // merah
  static const Color statusMenunggu = Color(0xFFF39C12);   // oranye
  static const Color statusDisetujui = Color(0xFF2ECC71);  // hijau
  static const Color statusDitolak = Color(0xFFE74C3C);    // merah
}
