import 'package:flutter/material.dart';

enum TransactionType { income, expense }

class TransactionItem {
  String id;
  String title;
  String category;
  double amount;
  TransactionType type;
  DateTime date;

  TransactionItem({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'type': type.name,
        'date': date.toIso8601String(),
      };

  factory TransactionItem.fromJson(Map<String, dynamic> json) => TransactionItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        amount: (json['amount'] as num).toDouble(),
        type: TransactionType.values.firstWhere(
          (value) => value.name == json['type'],
          orElse: () => TransactionType.expense,
        ),
        date: DateTime.parse(json['date'] as String),
      );
}

class TransactionFormData {
  final String title;
  final String category;
  final double amount;
  final TransactionType type;

  const TransactionFormData({
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
  });
}

class TransactionDialogResult {
  final String title;
  final String category;
  final double amount;
  final TransactionType type;

  const TransactionDialogResult({
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
  });
}
