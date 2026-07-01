import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

/// Card gelap di bagian atas yang menampilkan total saldo gabungan
/// dari semua rekening dan e-wallet.
class TotalBalanceCard extends StatelessWidget {
  final double totalBalance;

  const TotalBalanceCard({super.key, required this.totalBalance});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primaryDarker],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Saldo Gabungan', style: AppTextStyles.balanceLabel),
          const SizedBox(height: 8),
          Text(formatRupiah(totalBalance), style: AppTextStyles.balanceAmount),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.shield_outlined, size: 14, color: Colors.white60),
              const SizedBox(width: 6),
              Text(
                'Keamanan data terjamin oleh Kantongku',
                style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.6)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
