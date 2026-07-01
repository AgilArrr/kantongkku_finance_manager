import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Header kecil sebelum daftar akun, contoh: "Bank" dengan label "3 Rekening".
class SectionHeader extends StatelessWidget {
  final String title;
  final String countLabel;

  const SectionHeader({super.key, required this.title, required this.countLabel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.sectionTitle),
          Text(countLabel, style: AppTextStyles.sectionCount),
        ],
      ),
    );
  }
}
