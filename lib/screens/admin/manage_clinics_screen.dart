import 'package:flutter/material.dart';

import '../../models/clinic_model.dart';
import '../../services/clinic_service.dart';
import '../../utils/app_colors.dart';
import 'add_clinic_dialog.dart';
import 'edit_clinic_dialog.dart';

class ManageClinicsScreen extends StatelessWidget {
  final ClinicService? clinicService;
  final bool embedded;

  const ManageClinicsScreen({super.key, this.clinicService, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final service = clinicService ?? ClinicService();

    return Scaffold(
      backgroundColor: embedded ? Colors.transparent : AppColors.background,

      appBar: embedded
          ? null
          : AppBar(
        title: const Text('إدارة العيادات'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      floatingActionButton: embedded
          ? null
          : FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openAddClinic(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة عيادة'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (embedded) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'إدارة العيادات',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openAddClinic(context),
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة عيادة'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            Expanded(
              child: StreamBuilder<List<ClinicModel>>(
                stream: service.getClinics(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('فشل تحميل العيادات'));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final clinics = snapshot.data ?? [];

                  if (clinics.isEmpty) {
                    return const Center(child: Text('لا يوجد عيادات'));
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
          ],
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
              label: Text(clinic.isActive ? 'نشطة' : 'غير نشطة'),
              backgroundColor: clinic.isActive
                  ? Colors.green.shade100
                  : Colors.red.shade100,
            ),

            const SizedBox(width: 12),

            IconButton(
              tooltip: 'تعديل العيادة',
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              onPressed: () => _openEditClinic(context, clinic),
            ),
            IconButton(
              tooltip: clinic.isActive
                  ? 'تعطيل العيادة'
                  : 'تفعيل العيادة',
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
          title: Text(newStatus ? 'تفعيل العيادة' : 'تعطيل العيادة'),

          content: Text(
            newStatus
                ? 'هل أنت متأكد من تفعيل هذه العيادة؟'
                : 'هل أنت متأكد من تعطيل هذه العيادة؟',
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: newStatus ? AppColors.primary : Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(newStatus ? 'تفعيل' : 'تعطيل'),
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
                ? 'تم تفعيل العيادة بنجاح'
                : 'تم تعطيل العيادة بنجاح',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('فشل تحديث حالة العيادة'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
