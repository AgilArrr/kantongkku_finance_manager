import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'screens/auth_page.dart';
import 'screens/main_navigation.dart';
import 'services/auth_service.dart';
import 'services/transaction_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await SharedPreferences.getInstance();
  await TransactionStore.instance.load();
  runApp(const DompetApp());
}

class DompetApp extends StatefulWidget {
  const DompetApp({super.key});

  @override
  State<DompetApp> createState() => _DompetAppState();
}

class _DompetAppState extends State<DompetApp> {
  final _authService = AuthService();
  bool _isAuthenticated = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await _authService.isLoggedIn();
    if (!mounted) return;
    setState(() {
      _isAuthenticated = loggedIn;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kantongku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryDark,
          background: AppColors.background,
        ),
        fontFamily: AppTextStyles.fontFamily,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => _loading
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : (_isAuthenticated ? const MainNavigation() : const AuthPage()),
        '/home': (context) => const MainNavigation(),
      },
    );
  }
}
