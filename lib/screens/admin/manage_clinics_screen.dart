import 'package:flutter/material.dart';

import '../../models/clinic_model.dart';
import '../../services/clinic_service.dart';
import '../../utils/app_colors.dart';
import 'add_clinic_dialog.dart';
import 'edit_clinic_dialog.dart';

class ManageClinicsScreen extends StatelessWidget {
  final ClinicService? clinicService;

  const ManageClinicsScreen({super.key, this.clinicService});

  @override
  Widget build(BuildContext context) {
    final service = clinicService ?? ClinicService();

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Manage Clinics'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openAddClinic(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Clinic'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),
        child: StreamBuilder<List<ClinicModel>>(
          stream: service.getClinics(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Failed to load clinics'));
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final clinics = snapshot.data ?? [];

            if (clinics.isEmpty) {
              return const Center(child: Text('No clinics found'));
            }

            return ListView.builder(
              itemCount: clinics.length,
              itemBuilder: (context, index) {
                return _buildClinicCard(context, clinics[index]);
              },
            );
          },
        ),
      ),
    );
  }

  // Clinic Card
  Widget _buildClinicCard(BuildContext context, ClinicModel clinic) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          child: Icon(Icons.local_hospital),
        ),

        title: Text(clinic.name),

        subtitle: Text(clinic.email),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(clinic.isActive ? 'Active' : 'Inactive'),
              backgroundColor: clinic.isActive
                  ? Colors.green.shade100
                  : Colors.red.shade100,
            ),

            const SizedBox(width: 12),

            IconButton(
              tooltip: 'Edit Clinic',
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              onPressed: () => _openEditClinic(context, clinic),
            ),
            IconButton(
              tooltip: clinic.isActive
                  ? 'Deactivate Clinic'
                  : 'Activate Clinic',
              icon: Icon(
                clinic.isActive ? Icons.block : Icons.check_circle_outline,
                color: clinic.isActive ? Colors.red : Colors.green,
              ),
              onPressed: () => _confirmStatusChange(context, clinic),
            ),
          ],
        ),
      ),
    );
  }

  // Open Add Clinic Dialog
  void _openAddClinic(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AddClinicDialog(),
    );
  }

  // Open Edit Clinic Dialog
  void _openEditClinic(BuildContext context, ClinicModel clinic) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EditClinicDialog(clinic: clinic),
    );
  }

  // Confirm clinic status change
  Future<void> _confirmStatusChange(
    BuildContext context,
    ClinicModel clinic,
  ) async {
    final newStatus = !clinic.isActive;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(newStatus ? 'Activate Clinic' : 'Deactivate Clinic'),

          content: Text(
            newStatus
                ? 'Are you sure you want to activate this clinic?'
                : 'Are you sure you want to deactivate this clinic?',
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
      final service = clinicService ?? ClinicService();

      await service.updateClinicStatus(clinic: clinic, isActive: newStatus);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'Clinic activated successfully'
                : 'Clinic deactivated successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update clinic status'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
