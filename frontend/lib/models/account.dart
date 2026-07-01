import 'package:flutter/material.dart';

/// Jenis akun keuangan yang ditampilkan.
enum AccountType { bank, ewallet }

enum BankType { bca, mandiri, bri, bni, other }
enum EwalletType { gopay, dana, ovo, shopeepay, other }

class AccountBalanceHistory {
  final DateTime date;
  final double balance;

  const AccountBalanceHistory({required this.date, required this.balance});
}

class AccountTransactionCategory {
  final String name;
  final double total;
  final bool isExpense;

  const AccountTransactionCategory({
    required this.name,
    required this.total,
    required this.isExpense,
  });
}

/// Model rekening bank atau e-wallet yang lebih kaya fitur.
class Account {
  final String id;
  final String name;
  final String maskedNumber;
  double balance;
  final AccountType type;
  final Color iconBackgroundColor;
  final IconData icon;
  final Color iconColor;
  final String provider;
  final List<AccountBalanceHistory> balanceHistory;
  final List<AccountTransactionCategory> categories;

  Account({
    String? id,
    required this.name,
    required this.maskedNumber,
    required this.balance,
    required this.type,
    required this.iconBackgroundColor,
    required this.icon,
    required this.iconColor,
    this.provider = '',
    List<AccountBalanceHistory>? balanceHistory,
    List<AccountTransactionCategory>? categories,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        balanceHistory = balanceHistory ?? const [],
        categories = categories ?? const [];
}
