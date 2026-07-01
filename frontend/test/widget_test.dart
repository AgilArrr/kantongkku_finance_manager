import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'package:Dompetdj/screens/beranda_page.dart';
import 'package:Dompetdj/screens/riwayat_page.dart';

void main() {
  testWidgets('Beranda menampilkan ringkasan saldo dan rekening', (WidgetTester tester) async {
    await initializeDateFormatting('id_ID', null);
    await tester.pumpWidget(const MaterialApp(home: BerandaPage()));

    expect(find.text('Total Saldo Gabungan'), findsOneWidget);
    expect(find.text('Aksi cepat'), findsOneWidget);
    expect(find.text('Statistik keuangan'), findsOneWidget);
    expect(find.text('Bulan'), findsOneWidget);
    expect(find.text('Minggu'), findsOneWidget);
    expect(find.text('30 Hari'), findsOneWidget);
  });

  testWidgets('Riwayat menampilkan header transaksi', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: RiwayatPage()));

    expect(find.text('Riwayat Transaksi'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
  });
}
