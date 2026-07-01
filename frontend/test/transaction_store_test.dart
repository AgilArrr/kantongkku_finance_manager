import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:Dompetdj/models/transaction.dart';
import 'package:Dompetdj/services/transaction_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final store = TransactionStore.instance;
    await store.clear();
  });

  test('CRUD transaksi bekerja dan menyimpan data', () async {
    final store = TransactionStore.instance;

    await store.addTransaction(
      TransactionItem(
        id: '1',
        title: 'Gaji',
        category: 'Pendapatan',
        amount: 2000000,
        type: TransactionType.income,
        date: DateTime(2026, 7, 1),
      ),
    );

    expect(store.transactions.length, 1);
    expect(store.totalBalance, 2000000);

    await store.updateTransaction(
      TransactionItem(
        id: '1',
        title: 'Bonus',
        category: 'Pendapatan',
        amount: 2500000,
        type: TransactionType.income,
        date: DateTime(2026, 7, 1),
      ),
    );

    expect(store.transactions.first.title, 'Bonus');
    expect(store.totalBalance, 2500000);

    await store.deleteTransaction('1');
    expect(store.transactions, isEmpty);
  });
}
