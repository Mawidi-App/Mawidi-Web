
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../utils/app_colors.dart';
import '../../services/auth_service.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  // Logout
  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService().logout();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to sign out.'),
        ),
      );
    }
  }
  // Sidebar item
  Widget _menuItem({
    required IconData icon,
    required String title,
    required VoidCallback? onTap,
    bool selected = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: selected
            ? AppColors.primary
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: AppColors.white,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.white,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  // Sidebar
  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 240,
      color: AppColors.primaryDark,
      child: Column(
        children: [
          const SizedBox(height: 30),

          // Logo
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(width: 12),

              const Text(
                'Mawidi',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          const Text(
            'PLATFORM ADMIN',
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 12,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 20),

          _menuItem(
            icon: Icons.dashboard_outlined,
            title: 'Dashboard',
            selected: true,
            onTap: () {},
          ),

          _menuItem(
            icon: Icons.local_hospital_outlined,
            title: 'Clinics',
            onTap: () {
              _showComingSoon(context, 'Clinic Management');
            },
          ),

          _menuItem(
            icon: Icons.bar_chart_outlined,
            title: 'Statistics',
            onTap: () {
              _showComingSoon(context, 'Platform Statistics');
            },
          ),

          const Spacer(),

          const Divider(
            color: AppColors.secondary,
            indent: 20,
            endIndent: 20,
          ),

          _menuItem(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () => _logout(context),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showComingSoon(
      BuildContext context,
      String feature,
      ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Coming soon'),
      ),
    );
  }

  // Dashboard content
  Widget _buildContent() {
    final email =
        FirebaseAuth.instance.currentUser?.email ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome, Admin!',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Welcome to your Mawidi administration dashboard.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 30),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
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
                  'Login Successful',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'You are signed in as a Platform Admin.',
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
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >= 850;

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        actions: const [
          CircleAvatar(
            backgroundColor: AppColors.secondary,
            child: Icon(
              Icons.person_outline,
              color: AppColors.primaryDark,
            ),
          ),
          SizedBox(width: 20),
        ],
      ),

      drawer: !isWide
          ? Drawer(
        child: _buildSidebar(context),
      )
          : null,

      body: Row(
        children: [
          if (isWide) _buildSidebar(context),

          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }
}
