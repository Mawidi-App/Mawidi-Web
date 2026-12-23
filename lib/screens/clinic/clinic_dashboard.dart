import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import 'change_password_dialog.dart';
import 'clinic_profile_screen.dart';
import 'manage_doctors_screen.dart';

class ClinicDashboard extends StatelessWidget {
  final UserModel user;

  const ClinicDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mawidi - Clinic Dashboard'),
        backgroundColor: const Color(0xFF0D9488),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
            },
          ),
          IconButton(
            tooltip: 'Change Password',
            icon: const Icon(Icons.lock_reset),
            onPressed: () {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const ChangePasswordDialog(),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.local_hospital_outlined,
              size: 80,
              color: Color(0xFF0D9488),
            ),
            const SizedBox(height: 20),
            const Text(
              'Welcome, Clinic Manager!',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(user.email, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ClinicProfileScreen(user: user),
                  ),
                );
              },
              icon: const Icon(Icons.edit),
              label: const Text('Manage Clinic Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D9488),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ManageDoctorsScreen(user: user),
                  ),
                );
              },
              icon: const Icon(Icons.medical_services_outlined),
              label: const Text('Manage Doctors'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D9488),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
