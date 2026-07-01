import 'package:flutter/material.dart';
import '../models/account.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

/// Satu baris/card yang menampilkan ikon, nama, nomor rekening (disamarkan),
/// dan saldo dari sebuah akun bank atau e-wallet.
class AccountTile extends StatelessWidget {
  final Account account;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;

  const AccountTile({
    super.key,
    required this.account,
    this.onTap,
    this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: account.iconBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(account.icon, color: account.iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(account.name, style: AppTextStyles.accountName),
                    const SizedBox(height: 3),
                    Text(account.maskedNumber, style: AppTextStyles.accountNumber),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(formatRupiah(account.balance), style: AppTextStyles.accountBalance),
              IconButton(
                onPressed: onMoreTap,
                icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textSecondary),
                splashRadius: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
