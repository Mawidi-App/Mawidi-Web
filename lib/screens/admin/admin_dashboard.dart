import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../utils/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_sidebar.dart';
import 'manage_clinics_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 850;
    final sidebar = AppSidebar(
      roleLabel: 'مدير المنصة',
      onLogout: () => _logout(context),
      items: [
        SidebarItem(
          icon: Icons.dashboard_outlined,
          title: 'لوحة التحكم',
          selected: _selectedIndex == 0,
          onTap: () => _select(0),
        ),
        SidebarItem(
          icon: Icons.local_hospital_outlined,
          title: 'العيادات',
          selected: _selectedIndex == 1,
          onTap: () => _select(1),
        ),
        SidebarItem(
          icon: Icons.bar_chart_outlined,
          title: 'الإحصائيات',
          onTap: () => _showComingSoon(context, 'إحصائيات المنصة'),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('لوحة التحكم', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: const [
          CircleAvatar(
            backgroundColor: AppColors.secondary,
            child: Icon(Icons.person_outline, color: AppColors.primaryDark),
          ),
          SizedBox(width: 20),
        ],
      ),

      drawer: !isWide ? Drawer(child: sidebar) : null,

      body: Row(
        children: [
          if (isWide) sidebar,
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  void _select(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService().logout();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تعذر تسجيل الخروج.')));
    }
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$feature - قريباً')));
  }

  Widget _buildContent() {
    if (_selectedIndex == 1) {
      return const ManageClinicsScreen(embedded: true);
    }

    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أهلاً، أيها المدير!',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'أهلاً بك في لوحة تحكم منصة موعدي.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),

          const SizedBox(height: 30),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: AppColors.secondary,
                    child: Icon(
                      Icons.check_circle_outline,
                      color: AppColors.primary,
                      size: 42,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'تم تسجيل الدخول بنجاح',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'أنت مسجّل الدخول كمدير للمنصة.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    email,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
