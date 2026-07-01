import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Tombol hijau melayang "+ Tambah Rekening" di bagian bawah daftar.
class AddAccountButton extends StatelessWidget {
  final VoidCallback onPressed;

  const AddAccountButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 18),
            SizedBox(width: 8),
            Text('Tambah Rekening', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
