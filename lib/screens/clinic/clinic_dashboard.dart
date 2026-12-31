import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/app_sidebar.dart';
import 'change_password_dialog.dart';
import 'clinic_profile_screen.dart';
import 'manage_doctors_screen.dart';

class ClinicDashboard extends StatefulWidget {
  final UserModel user;

  const ClinicDashboard({super.key, required this.user});

  @override
  State<ClinicDashboard> createState() => _ClinicDashboardState();
}

class _ClinicDashboardState extends State<ClinicDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 850;
    final sidebar = AppSidebar(
      roleLabel: 'مدير العيادة',
      onLogout: () => AuthService().logout(),
      items: [
        SidebarItem(
          icon: Icons.dashboard_outlined,
          title: 'لوحة التحكم',
          selected: _selectedIndex == 0,
          onTap: () => _select(0),
        ),
        SidebarItem(
          icon: Icons.medical_services_outlined,
          title: 'إدارة الأطباء',
          selected: _selectedIndex == 1,
          onTap: () => _select(1),
        ),
        SidebarItem(
          icon: Icons.storefront_outlined,
          title: 'ملف العيادة',
          selected: _selectedIndex == 2,
          onTap: () => _select(2),
        ),
        SidebarItem(
          icon: Icons.lock_reset,
          title: 'تغيير كلمة المرور',
          onTap: _openChangePassword,
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('لوحة تحكم العيادة', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: !isWide ? Drawer(child: sidebar) : null,
      body: Row(
        children: [
          if (isWide) sidebar,
          Expanded(child: _buildContent(context)),
        ],
      ),
    );
  }

  void _select(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _buildContent(BuildContext context) {
    switch (_selectedIndex) {
      case 1:
        return ManageDoctorsScreen(user: widget.user, embedded: true);
      case 2:
        return ClinicProfileScreen(user: widget.user, embedded: true);
      default:
        return _buildHome(context);
    }
  }

  Widget _buildHome(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أهلاً بك!',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(widget.user.email, style: const TextStyle(color: AppColors.textSecondary, fontSize: 16)),
          const SizedBox(height: 30),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildActionCard(
                icon: Icons.medical_services_outlined,
                title: 'إدارة الأطباء',
                subtitle: 'إضافة الأطباء وتعديل بياناتهم ومواعيدهم',
                onTap: () => _select(1),
              ),
              _buildActionCard(
                icon: Icons.storefront_outlined,
                title: 'ملف العيادة',
                subtitle: 'تعديل بيانات العيادة ومعلومات التواصل',
                onTap: () => _select(2),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 280,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.secondary,
                  child: Icon(icon, color: AppColors.primaryDark),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openChangePassword() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const ChangePasswordDialog(),
    );
  }
}
