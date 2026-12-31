import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import '../admin/admin_dashboard.dart';
import '../clinic/clinic_dashboard.dart';
import 'login_screen.dart';

class AuthGuard extends StatelessWidget {
  const AuthGuard({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return _loading();
        }

        if (authSnapshot.hasError) {
          return _accessDenied();
        }

        final user = authSnapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          key: ValueKey(user.uid),
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _accessDenied();
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return _loading();
            }

            final data = snapshot.data?.data();

            if (data == null) {
              return _accessDenied();
            }

            final userModel = UserModel.fromMap(user.uid, data);

            // Check account status
            if (!userModel.isActive) {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                if (FirebaseAuth.instance.currentUser?.uid == user.uid) {
                  await FirebaseAuth.instance.signOut();
                }
              });

              return _accessDenied();
            }

            // Check account permissions
            if (!userModel.canAccessWeb) {
              return _accessDenied();
            }

            // Platform Admin
            if (userModel.isAdmin) {
              return const AdminDashboard();
            }

            // Clinic Manager
            if (userModel.isClinicAdmin) {
              return ClinicDashboard(user: userModel);
            }

            return _accessDenied();
          },
        );
      },
    );
  }

  Widget _loading() {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );
  }

  Widget _accessDenied() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 65, color: AppColors.error),
            const SizedBox(height: 20),
            const Text(
              'تم رفض الوصول',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
              },
              child: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );
  }
}
