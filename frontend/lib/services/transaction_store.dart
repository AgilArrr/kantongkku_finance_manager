import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction.dart';

class TransactionStore {
  TransactionStore._();

  static final TransactionStore instance = TransactionStore._();

  final List<TransactionItem> _transactions = [];
  List<TransactionItem> get transactions => List.unmodifiable(_transactions);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('transactions') ?? <String>[];
    _transactions
      ..clear()
      ..addAll(raw.map((item) => TransactionItem.fromJson(jsonDecode(item))).toList());
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addTransaction(TransactionItem transaction) async {
    _transactions.insert(0, transaction);
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    await _persist();
  }

  Future<void> updateTransaction(TransactionItem transaction) async {
    final index = _transactions.indexWhere((item) => item.id == transaction.id);
    if (index >= 0) {
      _transactions[index] = transaction;
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      await _persist();
    }
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((item) => item.id == id);
    await _persist();
  }

  Future<void> clear() async {
    _transactions.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('transactions');
  }

  double get totalBalance {
    return _transactions.fold<double>(0, (sum, item) {
      return item.type == TransactionType.income ? sum + item.amount : sum - item.amount;
    });
  }

  double get totalIncome {
    return _transactions
        .where((item) => item.type == TransactionType.income)
        .fold<double>(0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return _transactions
        .where((item) => item.type == TransactionType.expense)
        .fold<double>(0, (sum, item) => sum + item.amount);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _transactions.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList('transactions', encoded);
  }
}
