import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/account.dart';
import '../models/transaction.dart';
import '../services/transaction_store.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/account_tile.dart';
import '../widgets/finance_chart.dart';
import '../widgets/total_balance_card.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final _store = TransactionStore.instance;
  int _selectedChartPeriod = 0;

  ({double income, double expense}) _totalsForPeriod({required DateTime start, required DateTime end}) {
    final items = _store.transactions.where((transaction) {
      final sameOrAfterStart = !transaction.date.isBefore(start);
      final sameOrBeforeEnd = !transaction.date.isAfter(end);
      return sameOrAfterStart && sameOrBeforeEnd;
    });

    final income = items
        .where((transaction) => transaction.type == TransactionType.income)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);
    final expense = items
        .where((transaction) => transaction.type == TransactionType.expense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    return (income: income, expense: expense);
  }

  List<FinanceChartPoint> _buildPointsForPeriod(int period) {
    final now = DateTime.now();
    final points = <FinanceChartPoint>[];

    if (period == 0) {
      for (var index = 5; index >= 0; index--) {
        final monthDate = DateTime(now.year, now.month - index, 1);
        final start = DateTime(monthDate.year, monthDate.month, 1);
        final end = DateTime(monthDate.year, monthDate.month + 1, 0, 23, 59, 59);
        final totals = _totalsForPeriod(start: start, end: end);
        final netFlow = totals.income - totals.expense;
        final label = DateFormat.MMM('id_ID').format(monthDate);

        points.add(
          FinanceChartPoint(
            label: label.substring(0, label.length > 3 ? 3 : label.length),
            value: netFlow,
            color: netFlow >= 0 ? AppColors.accentGreen : AppColors.expense,
          ),
        );
      }
      return points;
    }

    if (period == 1) {
      for (var index = 3; index >= 0; index--) {
        final weekEnd = now.subtract(Duration(days: index * 7));
        final weekStart = weekEnd.subtract(const Duration(days: 6));
        final totals = _totalsForPeriod(start: weekStart, end: weekEnd);
        final netFlow = totals.income - totals.expense;

        points.add(
          FinanceChartPoint(
            label: 'M${4 - index}',
            value: netFlow,
            color: netFlow >= 0 ? AppColors.accentGreen : AppColors.expense,
          ),
        );
      }
      return points;
    }

    for (var index = 5; index >= 0; index--) {
      final groupEnd = now.subtract(Duration(days: index * 5));
      final groupStart = groupEnd.subtract(const Duration(days: 4));
      final totals = _totalsForPeriod(start: groupStart, end: groupEnd);
      final netFlow = totals.income - totals.expense;

      points.add(
        FinanceChartPoint(
          label: 'D${index + 1}',
          value: netFlow,
          color: netFlow >= 0 ? AppColors.accentGreen : AppColors.expense,
        ),
      );
    }

    return points;
  }

  List<Widget> _buildSummaryBadges({required double income, required double expense}) {
    return [
      _SummaryBadge(label: 'Pemasukan', value: formatRupiah(income), color: AppColors.accentGreen),
      _SummaryBadge(label: 'Pengeluaran', value: formatRupiah(expense), color: AppColors.expense),
    ];
  }

  @override
  void initState() {
    super.initState();
    _store.load().then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final chartPoints = _buildPointsForPeriod(_selectedChartPeriod);
    final now = DateTime.now();
    final chartRange = _selectedChartPeriod == 0
        ? (
            start: DateTime(now.year, now.month - 5, 1),
            end: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
          )
        : _selectedChartPeriod == 1
            ? (
                start: now.subtract(const Duration(days: 27)),
                end: now,
              )
            : (
                start: now.subtract(const Duration(days: 29)),
                end: now,
              );
    final chartTotals = _totalsForPeriod(start: chartRange.start, end: chartRange.end);
    final chartTitle = _selectedChartPeriod == 0
        ? 'Aktivitas per bulan'
        : _selectedChartPeriod == 1
            ? 'Aktivitas per minggu'
            : 'Aktivitas 30 hari';

    final accounts = [
      Account(
        name: 'Bank BCA',
        maskedNumber: '•••• 1234',
        balance: 12500000,
        type: AccountType.bank,
        iconBackgroundColor: AppColors.iconBcaBg,
        icon: Icons.account_balance,
        iconColor: const Color(0xFF1E5BFF),
      ),
      Account(
        name: 'GoPay',
        maskedNumber: '•••• 5678',
        balance: 3200000,
        type: AccountType.ewallet,
        iconBackgroundColor: AppColors.iconGopayBg,
        icon: Icons.wallet,
        iconColor: AppColors.accentGreen,
      ),
      Account(
        name: 'Mandiri',
        maskedNumber: '•••• 9012',
        balance: 8500000,
        type: AccountType.bank,
        iconBackgroundColor: AppColors.iconMandiriBg,
        icon: Icons.account_balance_wallet,
        iconColor: const Color(0xFFFF8C00),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header: Welcome Text & Avatar
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat datang',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Kantongku',
                            style: AppTextStyles.heading,
                          ),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primaryDark,
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Total Balance Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: TotalBalanceCard(totalBalance: _store.totalBalance),
              ),
            ),

            // Section Title: Aksi Cepat
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Aksi cepat', style: AppTextStyles.sectionTitle),
                    Text(
                      'Lihat semua',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.accentGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Quick Action Buttons
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.add_circle_outline,
                        title: 'Tambah Saldo',
                        color: AppColors.accentGreen,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.remove_circle_outline,
                        title: 'Catat\nPengeluaran',
                        color: AppColors.expense,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Section Title: Statistik Keuangan
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Text('Statistik keuangan', style: AppTextStyles.sectionTitle),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    FinanceChart(
                      title: chartTitle,
                      points: chartPoints,
                      type: _selectedChartPeriod == 0 ? FinanceChartType.line : FinanceChartType.bars,
                      badges: _buildSummaryBadges(income: chartTotals.income, expense: chartTotals.expense),
                      showPeriodToggle: true,
                      periodLabels: const ['Bulan', 'Minggu', '30 Hari'],
                      initialSelectedPeriod: _selectedChartPeriod,
                      onPeriodChanged: (index) => setState(() => _selectedChartPeriod = index),
                    ),
                  ],
                ),
              ),
            ),

            // Section Title: Rekening
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Rekening', style: AppTextStyles.sectionTitle),
                    Text('3 akun', style: AppTextStyles.sectionCount),
                  ],
                ),
              ),
            ),

            // List of Accounts
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final account = accounts[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: AccountTile(account: account),
                  );
                },
                childCount: accounts.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryBadge({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          children: [
            TextSpan(text: '$label: ', style: TextStyle(color: color)),
            TextSpan(text: value, style: const TextStyle(color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}