import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _authService = AuthService();
  UserProfile _profile = UserProfile(id: '1', name: 'Ayu Putri', email: 'ayup@finance.app', phone: '0812-3456-7890', plan: 'Premium Member');

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _profile = UserProfile(
        id: prefs.getString('profile_id') ?? '1',
        name: prefs.getString('profile_name') ?? 'Ayu Putri',
        email: prefs.getString('profile_email') ?? 'ayup@finance.app',
        phone: prefs.getString('profile_phone') ?? '0812-3456-7890',
        plan: prefs.getString('profile_plan') ?? 'Premium Member',
      );
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_id', _profile.id);
    await prefs.setString('profile_name', _profile.name);
    await prefs.setString('profile_email', _profile.email);
    await prefs.setString('profile_phone', _profile.phone);
    await prefs.setString('profile_plan', _profile.plan);
  }

  Future<void> _showProfileEditor() async {
    final nameController = TextEditingController(text: _profile.name);
    final emailController = TextEditingController(text: _profile.email);
    final phoneController = TextEditingController(text: _profile.phone);
    final planController = TextEditingController(text: _profile.plan);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profil'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama')),
                const SizedBox(height: 10),
                TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 10),
                TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Nomor HP')),
                const SizedBox(height: 10),
                TextField(controller: planController, decoration: const InputDecoration(labelText: 'Status / Plan')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                setState(() {
                  _profile.name = nameController.text.trim();
                  _profile.email = emailController.text.trim();
                  _profile.phone = phoneController.text.trim();
                  _profile.plan = planController.text.trim();
                });
                _saveProfile();
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_id');
    await prefs.remove('profile_name');
    await prefs.remove('profile_email');
    await prefs.remove('profile_phone');
    await prefs.remove('profile_plan');
    setState(() {
      _profile = UserProfile(id: '1', name: 'Ayu Putri', email: 'ayup@finance.app', phone: '0812-3456-7890', plan: 'Premium Member');
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil dihapus.')));
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Profil', style: AppTextStyles.heading),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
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
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primaryDark,
                      child: Icon(Icons.person, color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_profile.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const SizedBox(height: 4),
                          Text(_profile.email, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                          const SizedBox(height: 6),
                          Text(_profile.plan, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accentGreen)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('Pengaturan', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 10),
              InkWell(
                onTap: _showProfileEditor,
                child: _ProfileOption(icon: Icons.person_outline, title: 'Edit Profil', subtitle: 'Ubah nama dan data diri'),
              ),
              InkWell(
                onTap: _deleteProfile,
                child: _ProfileOption(icon: Icons.delete_outline, title: 'Hapus Profil', subtitle: 'Reset data profil ke default'),
              ),
              InkWell(
                onTap: () {},
                child: _ProfileOption(icon: Icons.security_outlined, title: 'Keamanan', subtitle: 'Password dan verifikasi akun'),
              ),
              InkWell(
                onTap: () {},
                child: _ProfileOption(icon: Icons.notifications_none, title: 'Notifikasi', subtitle: 'Atur pengingat dan alert'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout_outlined),
                  label: const Text('Keluar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ProfileOption({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.iconBcaBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
