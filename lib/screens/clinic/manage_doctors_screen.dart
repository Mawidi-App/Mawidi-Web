
import 'package:flutter/material.dart';

import '../../models/doctor_model.dart';
import '../../models/user_model.dart';
import '../../services/doctor_service.dart';
import '../../utils/app_colors.dart';
import 'doctor_form_dialog.dart';
import 'manage_schedule_screen.dart';

class ManageDoctorsScreen extends StatelessWidget {
  final UserModel user;
  final DoctorService? doctorService;

  const ManageDoctorsScreen({
    super.key,
    required this.user,
    this.doctorService,
  });

  @override
  Widget build(BuildContext context) {
    final service = doctorService ?? DoctorService();
    final clinicId = user.clinicId;

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Manage Doctors'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      floatingActionButton: clinicId == null || clinicId.isEmpty
          ? null
          : FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openDoctorForm(context, clinicId),
        icon: const Icon(Icons.add),
        label: const Text('Add Doctor'),
      ),

      body: clinicId == null || clinicId.isEmpty
          ? const Center(child: Text('Clinic ID was not found.'))
          : Padding(
        padding: const EdgeInsets.all(24),
        child: StreamBuilder<List<DoctorModel>>(
          stream: service.getDoctorsByClinic(clinicId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Failed to load doctors'));
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final doctors = snapshot.data ?? [];

            if (doctors.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.medical_services_outlined,
                      size: 60,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(height: 12),
                    Text('No doctors found'),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: doctors.length,
              itemBuilder: (context, index) {
                return _buildDoctorCard(
                  context,
                  service,
                  clinicId,
                  doctors[index],
                );
              },
            );
          },
        ),
      ),
    );
  }

  // Doctor Card
  Widget _buildDoctorCard(
      BuildContext context,
      DoctorService service,
      String clinicId,
      DoctorModel doctor,
      ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          child: Icon(Icons.person),
        ),

        title: Text(doctor.name),

        subtitle: Text(
          '${doctor.specialty} • ${doctor.consultationFee.toStringAsFixed(2)} ₪',
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: doctor.isActive ? 'Tap to deactivate' : 'Tap to activate',
              child: ActionChip(
                label: Text(doctor.isActive ? 'Active' : 'Inactive'),
                backgroundColor: doctor.isActive
                    ? Colors.green.shade100
                    : Colors.red.shade100,
                onPressed: () => _confirmStatusChange(context, service, doctor),
              ),
            ),

            const SizedBox(width: 12),

            IconButton(
              tooltip: 'Manage Schedule',
              icon: const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primary,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ManageScheduleScreen(doctor: doctor),
                ),
              ),
            ),

            const SizedBox(width: 4),

            IconButton(
              tooltip: 'Edit Doctor',
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              onPressed: () => _openDoctorForm(context, clinicId, doctor),
            ),
          ],
        ),
      ),
    );
  }

  // Open Add / Edit Doctor Dialog
  void _openDoctorForm(
      BuildContext context,
      String clinicId, [
        DoctorModel? doctor,
      ]) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DoctorFormDialog(
        clinicId: clinicId,
        doctor: doctor,
        doctorService: doctorService,
      ),
    );
  }

  // Confirm doctor status change
  Future<void> _confirmStatusChange(
      BuildContext context,
      DoctorService service,
      DoctorModel doctor,
      ) async {
    final newStatus = !doctor.isActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(newStatus ? 'Activate Doctor' : 'Deactivate Doctor'),

          content: Text(
            newStatus
                ? 'Are you sure you want to activate this doctor?'
                : 'Are you sure you want to deactivate this doctor? '
                'Patients will not be able to book new appointments.',
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: newStatus ? AppColors.primary : Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(newStatus ? 'Activate' : 'Deactivate'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await service.updateDoctorStatus(
        doctorId: doctor.id,
        isActive: newStatus,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'Doctor activated successfully'
                : 'Doctor deactivated successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update doctor status'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}