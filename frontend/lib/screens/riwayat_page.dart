import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/transaction_store.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final _store = TransactionStore.instance;

  @override
  void initState() {
    super.initState();
    _store.load().then((_) => setState(() {}));
  }

  void _showTransactionDialog({TransactionItem? existing}) {
    final titleController = TextEditingController(text: existing?.title ?? '');
    final categoryController =
        TextEditingController(text: existing?.category ?? '');
    final amountController =
        TextEditingController(text: existing?.amount.toString() ?? '');
    TransactionType selectedType = existing?.type ?? TransactionType.expense;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existing == null ? 'Tambah Transaksi' : 'Edit Transaksi'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration:
                      const InputDecoration(labelText: 'Judul transaksi'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Nominal'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<TransactionType>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Jenis'),
                  items: const [
                    DropdownMenuItem(
                        value: TransactionType.income,
                        child: Text('Pemasukan')),
                    DropdownMenuItem(
                        value: TransactionType.expense,
                        child: Text('Pengeluaran')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedType = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                final category = categoryController.text.trim();
                final amount = double.tryParse(amountController.text) ?? 0;

                if (title.isEmpty || category.isEmpty || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Isi semua data dengan benar.')),
                  );
                  return;
                }

                if (existing == null) {
                  _store.addTransaction(
                    TransactionItem(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title,
                      category: category,
                      amount: amount,
                      type: selectedType,
                      date: DateTime.now(),
                    ),
                  );
                } else {
                  final updated = TransactionItem(
                    id: existing.id,
                    title: title,
                    category: category,
                    amount: amount,
                    type: selectedType,
                    date: existing.date,
                  );
                  _store.updateTransaction(updated);
                }

                setState(() {});
                Navigator.pop(context);
              },
              child: Text(existing == null ? 'Tambah' : 'Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _deleteTransaction(String id) async {
    await _store.deleteTransaction(id);
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Transaksi dihapus.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTransactionDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
        backgroundColor: AppColors.primaryDark,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Riwayat Transaksi', style: AppTextStyles.heading),
                        SizedBox(height: 4),
                        Text('Transaksi',
                            style: TextStyle(
                                fontSize: 14, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.filter_list,
                        color: AppColors.primaryDark),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _store.transactions.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada transaksi',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _store.transactions.length,
                        itemBuilder: (context, index) {
                          final item = _store.transactions[index];
                          final isIncome = item.type == TransactionType.income;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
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
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: isIncome
                                        ? AppColors.iconGopayBg
                                        : AppColors.iconMandiriBg,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    isIncome
                                        ? Icons.arrow_downward
                                        : Icons.arrow_upward,
                                    color: isIncome
                                        ? AppColors.accentGreen
                                        : AppColors.expense,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item.title,
                                          style: AppTextStyles.accountName),
                                      const SizedBox(height: 3),
                                      Text(item.category,
                                          style: AppTextStyles.accountNumber),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${item.date.day}/${item.date.month}/${item.date.year}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${isIncome ? '+' : '-'}${formatRupiah(item.amount)}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: isIncome
                                            ? AppColors.accentGreen
                                            : AppColors.expense,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () =>
                                              _showTransactionDialog(
                                                  existing: item),
                                          icon: const Icon(Icons.edit_outlined,
                                              size: 18),
                                          splashRadius: 18,
                                          color: AppColors.primaryDark,
                                        ),
                                        IconButton(
                                          onPressed: () =>
                                              _deleteTransaction(item.id),
                                          icon: const Icon(Icons.delete_outline,
                                              size: 18),
                                          splashRadius: 18,
                                          color: AppColors.expense,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
