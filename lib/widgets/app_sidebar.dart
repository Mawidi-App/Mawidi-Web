import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class SidebarItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool selected;

  const SidebarItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.selected = false,
  });
}

class AppSidebar extends StatelessWidget {
  final String roleLabel;
  final List<SidebarItem> items;
  final VoidCallback onLogout;

  const AppSidebar({
    super.key,
    required this.roleLabel,
    required this.items,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: AppColors.primaryDark,
      child: Column(
        children: [
          const SizedBox(height: 30),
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
                child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
              ),
              const SizedBox(width: 12),
              const Text(
                'موعدي',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Text(
            roleLabel,
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 12,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          for (final item in items) _buildItem(item),
          const Spacer(),
          const Divider(color: AppColors.secondary, indent: 20, endIndent: 20),
          _buildItem(
            SidebarItem(icon: Icons.logout, title: 'تسجيل الخروج', onTap: onLogout),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildItem(SidebarItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: item.selected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(item.icon, color: AppColors.white),
        title: Text(item.title, style: const TextStyle(color: AppColors.white)),
        onTap: item.onTap,
      ),
    );
  }
}
