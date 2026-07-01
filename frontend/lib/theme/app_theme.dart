import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFF5F6FA);
  static const Color primaryDark = Color(0xFF1E2742);
  static const Color primaryDarker = Color(0xFF12182C);
  static const Color accentGreen = Color(0xFF00C896);
  static const Color textPrimary = Color(0xFF1A1D29);
  static const Color textSecondary = Color(0xFF8C90A1);
  static const Color cardBackground = Colors.white;
  static const Color divider = Color(0xFFEEF0F4);
  static const Color iconBcaBg = Color(0xFFE9F0FF);
  static const Color iconMandiriBg = Color(0xFFFFF3E0);
  static const Color iconGopayBg = Color(0xFFE6FAF3);
  static const Color iconDanaBg = Color(0xFFE6F4FF);
  static const Color income = Color(0xFF00C896);
  static const Color expense = Color(0xFFFF5B5B);
  static const Color transferColor = Color(0xFF7B61FF);
}

class AppTextStyles {
  static const String fontFamily = 'Roboto';

  static const TextStyle heading = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle balanceLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: Colors.white70,
  );

  static const TextStyle balanceAmount = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionCount = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle accountName = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle accountNumber = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle accountBalance = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
}