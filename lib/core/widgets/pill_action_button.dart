import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Tombol pill kuning bergaya sama seperti referensi (mirip tombol
/// menu di halaman linktree kampus): kuning, border hitam, rounded penuh.
class PillActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? trailingIcon;

  const PillActionButton({
    super.key,
    required this.label,
    required this.onTap,
    this.trailingIcon = Icons.more_vert,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.buttonYellow,
      borderRadius: BorderRadius.circular(40),
      child: InkWell(
        borderRadius: BorderRadius.circular(40),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: AppColors.black, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.black,
                ),
              ),
              if (trailingIcon != null)
                Icon(trailingIcon, color: AppColors.black),
            ],
          ),
        ),
      ),
    );
  }
}
