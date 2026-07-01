import 'package:intl/intl.dart';

/// Mengubah angka menjadi format Rupiah, contoh: 4200000 -> "Rp 4.200.000"
String formatRupiah(double amount) {
  final formatter = NumberFormat.decimalPattern('id_ID');
  return 'Rp ${formatter.format(amount)}';
}
