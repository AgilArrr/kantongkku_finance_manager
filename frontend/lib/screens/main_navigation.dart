import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'beranda_page.dart';
import 'kantong_page.dart';
import 'riwayat_page.dart';
import 'profil_page.dart';

/// Halaman induk yang mengatur bottom navigation bar
/// dan perpindahan antar 4 tab: Beranda, Kantong, Riwayat, Profil.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 1; // Default tampil di tab "Kantong" sesuai contoh gambar

  final List<Widget> _pages = const [
    BerandaPage(),
    KantongPage(),
    RiwayatPage(),
    ProfilPage(),
  ];

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primaryDark,
        unselectedItemColor: AppColors.textSecondary,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Kantong'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
