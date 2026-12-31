import 'package:flutter/material.dart';

import '../../../models/doctor_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/specialty_icons.dart';

// Gradient profile banner shown at the top of ManageScheduleScreen
class DoctorScheduleHeader extends StatelessWidget {
  final DoctorModel doctor;

  const DoctorScheduleHeader({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white24,
            backgroundImage: doctor.photoUrl != null && doctor.photoUrl!.isNotEmpty
                ? NetworkImage(doctor.photoUrl!)
                : null,
            child: doctor.photoUrl == null || doctor.photoUrl!.isEmpty
                ? Icon(specialtyIcon(doctor.specialty), color: Colors.white, size: 30)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctor.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  doctor.specialty,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
