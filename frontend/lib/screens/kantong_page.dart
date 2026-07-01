import 'package:flutter/material.dart';
import '../models/account.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../widgets/finance_chart.dart';
import '../widgets/total_balance_card.dart';
import '../widgets/section_header.dart';
import '../widgets/account_tile.dart';
import '../widgets/add_account_button.dart';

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

class KantongPage extends StatefulWidget {
  const KantongPage({super.key});

  @override
  State<KantongPage> createState() => _KantongPageState();
}

class _KantongPageState extends State<KantongPage> {
  final List<Account> _bankAccounts = [
    Account(
      name: 'BCA Personal',
      maskedNumber: '8820 •••• 1290',
      balance: 4200000,
      type: AccountType.bank,
      provider: 'BCA',
      iconBackgroundColor: AppColors.iconBcaBg,
      icon: Icons.account_balance,
      iconColor: const Color(0xFF1565C0),
      balanceHistory: [
        AccountBalanceHistory(date: DateTime(2026, 6, 1), balance: 4000000),
        AccountBalanceHistory(date: DateTime(2026, 6, 15), balance: 4200000),
      ],
      categories: [
        const AccountTransactionCategory(name: 'Belanja', total: 320000, isExpense: true),
        const AccountTransactionCategory(name: 'Gaji', total: 5000000, isExpense: false),
      ],
    ),
    Account(
      name: 'Mandiri Tabungan',
      maskedNumber: '1320 •••• 8411',
      balance: 850000,
      type: AccountType.bank,
      provider: 'Mandiri',
      iconBackgroundColor: AppColors.iconMandiriBg,
      icon: Icons.account_balance,
      iconColor: const Color(0xFFEF6C00),
      balanceHistory: [
        AccountBalanceHistory(date: DateTime(2026, 6, 4), balance: 700000),
        AccountBalanceHistory(date: DateTime(2026, 6, 16), balance: 850000),
      ],
      categories: [
        const AccountTransactionCategory(name: 'Tagihan', total: 180000, isExpense: true),
        const AccountTransactionCategory(name: 'Transfer', total: 1000000, isExpense: false),
      ],
    ),
  ];

  final List<Account> _eWallets = [
    Account(
      name: 'GoPay',
      maskedNumber: '0812 •••• 7721',
      balance: 450000,
      type: AccountType.ewallet,
      provider: 'GoPay',
      iconBackgroundColor: AppColors.iconGopayBg,
      icon: Icons.account_balance_wallet,
      iconColor: const Color(0xFF00B14F),
      balanceHistory: [
        AccountBalanceHistory(date: DateTime(2026, 6, 2), balance: 300000),
        AccountBalanceHistory(date: DateTime(2026, 6, 17), balance: 450000),
      ],
      categories: [
        const AccountTransactionCategory(name: 'Makan', total: 120000, isExpense: true),
        const AccountTransactionCategory(name: 'Top Up', total: 500000, isExpense: false),
      ],
    ),
    Account(
      name: 'Dana',
      maskedNumber: '0812 •••• 7721',
      balance: 250000,
      type: AccountType.ewallet,
      provider: 'Dana',
      iconBackgroundColor: AppColors.iconDanaBg,
      icon: Icons.account_balance_wallet,
      iconColor: const Color(0xFF118EEA),
      balanceHistory: [
        AccountBalanceHistory(date: DateTime(2026, 6, 6), balance: 180000),
        AccountBalanceHistory(date: DateTime(2026, 6, 18), balance: 250000),
      ],
      categories: [
        const AccountTransactionCategory(name: 'Transport', total: 90000, isExpense: true),
        const AccountTransactionCategory(name: 'Refund', total: 150000, isExpense: false),
      ],
    ),
  ];

  double get _totalBalance {
    final bankTotal = _bankAccounts.fold<double>(0, (sum, a) => sum + a.balance);
    final walletTotal = _eWallets.fold<double>(0, (sum, a) => sum + a.balance);
    return bankTotal + walletTotal;
  }

  void _showAccountForm({Account? existing, required AccountType type}) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final numberController = TextEditingController(text: existing?.maskedNumber ?? '');
    final balanceController = TextEditingController(text: existing?.balance.toString() ?? '');
    final categoryController = TextEditingController(
      text: existing?.categories.map((c) => c.name).join(', ') ?? '',
    );
    final providerOptions = type == AccountType.bank
        ? ['BCA', 'Mandiri', 'BRI', 'BNI', 'Lainnya']
        : ['GoPay', 'Dana', 'OVO', 'ShopeePay', 'Lainnya'];
    String selectedProvider = existing?.provider ?? providerOptions.first;
    final iconColor = type == AccountType.bank ? const Color(0xFF1565C0) : AppColors.accentGreen;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existing == null ? 'Tambah Rekening' : 'Edit Rekening'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama rekening'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: numberController,
                  decoration: const InputDecoration(labelText: 'Nomor / alias'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: balanceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Saldo'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedProvider,
                  decoration: const InputDecoration(labelText: 'Provider / Bank'),
                  items: providerOptions
                      .map((option) => DropdownMenuItem(value: option, child: Text(option)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedProvider = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Kategori transaksi (pisahkan dengan koma)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final number = numberController.text.trim();
                final balance = double.tryParse(balanceController.text) ?? 0;
                final provider = selectedProvider.trim();
                final categoriesInput = categoryController.text
                    .split(',')
                    .map((item) => item.trim())
                    .where((item) => item.isNotEmpty)
                    .toList();

                if (name.isEmpty || number.isEmpty || balance < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lengkapi data rekening dengan benar.')),
                  );
                  return;
                }

                setState(() {
                  final history = existing?.balanceHistory ?? <AccountBalanceHistory>[];
                  final shouldAppendHistory = existing == null || existing!.balance != balance;
                  final nextHistory = shouldAppendHistory
                      ? [
                          ...history,
                          AccountBalanceHistory(date: DateTime.now(), balance: balance),
                        ]
                      : history;

                  final categories = categoriesInput.isEmpty
                      ? [const AccountTransactionCategory(name: 'Umum', total: 0, isExpense: true)]
                      : categoriesInput
                          .map((categoryName) => AccountTransactionCategory(
                                name: categoryName,
                                total: 0,
                                isExpense: true,
                              ))
                          .toList();

                  final newAccount = Account(
                    name: name,
                    maskedNumber: number,
                    balance: balance,
                    type: type,
                    provider: provider,
                    iconBackgroundColor: type == AccountType.bank ? AppColors.iconBcaBg : AppColors.iconGopayBg,
                    icon: type == AccountType.bank ? Icons.account_balance : Icons.account_balance_wallet,
                    iconColor: iconColor,
                    balanceHistory: nextHistory,
                    categories: categories,
                  );

                  if (existing == null) {
                    if (type == AccountType.bank) {
                      _bankAccounts.insert(0, newAccount);
                    } else {
                      _eWallets.insert(0, newAccount);
                    }
                  } else {
                    final targetList = type == AccountType.bank ? _bankAccounts : _eWallets;
                    final index = targetList.indexWhere((item) => item.name == existing.name && item.maskedNumber == existing.maskedNumber);
                    if (index >= 0) {
                      targetList[index] = newAccount;
                    }
                  }
                });

                Navigator.pop(context);
              },
              child: Text(existing == null ? 'Simpan' : 'Update'),
            ),
          ],
        );
      },
    );
  }

  void _onAddAccount() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pilih jenis rekening'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.account_balance),
                title: const Text('Bank'),
                onTap: () {
                  Navigator.pop(context);
                  _showAccountForm(type: AccountType.bank);
                },
              ),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet),
                title: const Text('E-Wallet'),
                onTap: () {
                  Navigator.pop(context);
                  _showAccountForm(type: AccountType.ewallet);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _onAccountTap(Account account) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(account.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(account.provider.isEmpty ? 'Rekening' : account.provider, style: const TextStyle(color: AppColors.accentGreen, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(account.maskedNumber, style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.iconBcaBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined, color: AppColors.primaryDark),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Saldo saat ini', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          Text(formatRupiah(account.balance), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Kategori transaksi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (account.categories.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: account.categories.map((category) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: category.isExpense ? AppColors.iconMandiriBg : AppColors.iconGopayBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${category.name} • ${formatRupiah(category.total)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 16),
              const Text('Grafik saldo rekening', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              FinanceChart(
                title: 'Perkembangan saldo',
                points: account.balanceHistory.isEmpty
                    ? [FinanceChartPoint(label: 'Now', value: 0, color: account.type == AccountType.bank ? const Color(0xFF1565C0) : const Color(0xFF00B14F))]
                    : account.balanceHistory
                        .map((history) => FinanceChartPoint(
                              label: '${history.date.day}/${history.date.month}',
                              value: history.balance,
                              color: account.type == AccountType.bank ? const Color(0xFF1565C0) : const Color(0xFF00B14F),
                            ))
                        .toList(),
                type: FinanceChartType.line,
                badges: [
                  _SummaryBadge(
                    label: 'Pemasukan',
                    value: formatRupiah(account.categories.where((category) => !category.isExpense).fold<double>(0, (sum, category) => sum + category.total)),
                    color: AppColors.accentGreen,
                  ),
                  _SummaryBadge(
                    label: 'Pengeluaran',
                    value: formatRupiah(account.categories.where((category) => category.isExpense).fold<double>(0, (sum, category) => sum + category.total)),
                    color: AppColors.expense,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Riwayat saldo', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (account.balanceHistory.isNotEmpty)
                ...account.balanceHistory.map((history) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${history.date.day}/${history.date.month}/${history.date.year}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                          Text(formatRupiah(history.balance), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    )),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showAccountForm(existing: account, type: account.type);
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        setState(() {
                          if (account.type == AccountType.bank) {
                            _bankAccounts.removeWhere((item) => item.name == account.name && item.maskedNumber == account.maskedNumber);
                          } else {
                            _eWallets.removeWhere((item) => item.name == account.name && item.maskedNumber == account.maskedNumber);
                          }
                        });
                      },
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: const Text('Hapus', style: TextStyle(color: Colors.red)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _onMoreTap(Account account) {
    _onAccountTap(account);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.textPrimary),
        title: const Text('Daftar Rekening & E-Wallet', style: AppTextStyles.heading),
        centerTitle: false,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFFE5E7EB),
              child: Icon(Icons.person_outline, size: 18, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            TotalBalanceCard(totalBalance: _totalBalance),
            const SizedBox(height: 24),

            SectionHeader(title: 'Bank', countLabel: '${_bankAccounts.length} Rekening'),
            ..._bankAccounts.map(
              (acc) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AccountTile(
                  account: acc,
                  onTap: () => _onAccountTap(acc),
                  onMoreTap: () => _onMoreTap(acc),
                ),
              ),
            ),
            const SizedBox(height: 14),

            SectionHeader(title: 'E-Wallet/Digital', countLabel: '${_eWallets.length} Akun'),
            ..._eWallets.map(
              (acc) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AccountTile(
                  account: acc,
                  onTap: () => _onAccountTap(acc),
                  onMoreTap: () => _onMoreTap(acc),
                ),
              ),
            ),
            const SizedBox(height: 16),

            AddAccountButton(onPressed: _onAddAccount),
          ],
        ),
      ),
    );
  }
}
