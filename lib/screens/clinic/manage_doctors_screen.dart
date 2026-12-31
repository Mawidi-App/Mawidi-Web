
import 'package:flutter/material.dart';

import '../../models/doctor_model.dart';
import '../../models/user_model.dart';
import '../../services/doctor_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/specialty_icons.dart';
import 'doctor_form_dialog.dart';
import 'manage_schedule_screen.dart';

class ManageDoctorsScreen extends StatelessWidget {
  final UserModel user;
  final DoctorService? doctorService;
  final bool embedded;

  const ManageDoctorsScreen({
    super.key,
    required this.user,
    this.doctorService,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final service = doctorService ?? DoctorService();
    final clinicId = user.clinicId;

    return Scaffold(
      backgroundColor: embedded ? Colors.transparent : AppColors.background,

      appBar: embedded
          ? null
          : AppBar(
        title: const Text('إدارة الأطباء'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      floatingActionButton: embedded || clinicId == null || clinicId.isEmpty
          ? null
          : FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openDoctorForm(context, clinicId),
        icon: const Icon(Icons.add),
        label: const Text('إضافة طبيب'),
      ),

      body: clinicId == null || clinicId.isEmpty
          ? const Center(child: Text('لم يتم العثور على معرّف العيادة.'))
          : Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (embedded) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'إدارة الأطباء',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openDoctorForm(context, clinicId),
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة طبيب'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            Expanded(
              child: StreamBuilder<List<DoctorModel>>(
                stream: service.getDoctorsByClinic(clinicId),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('فشل تحميل الأطباء'));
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
                          Text('لا يوجد أطباء'),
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
          ],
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
        leading: CircleAvatar(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          backgroundImage: doctor.photoUrl != null && doctor.photoUrl!.isNotEmpty
              ? NetworkImage(doctor.photoUrl!)
              : null,
          child: doctor.photoUrl == null || doctor.photoUrl!.isEmpty
              ? Icon(specialtyIcon(doctor.specialty))
              : null,
        ),

        title: Text(doctor.name),

        subtitle: Text(
          '${doctor.specialty} • ${doctor.consultationFee.toStringAsFixed(2)} ₪',
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: doctor.isActive ? 'اضغط للتعطيل' : 'اضغط للتفعيل',
              child: ActionChip(
                label: Text(doctor.isActive ? 'نشط' : 'غير نشط'),
                backgroundColor: doctor.isActive
                    ? Colors.green.shade100
                    : Colors.red.shade100,
                onPressed: () => _confirmStatusChange(context, service, doctor),
              ),
            ),

            const SizedBox(width: 12),

            IconButton(
              tooltip: 'إدارة المواعيد',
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
              tooltip: 'تعديل الطبيب',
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
          title: Text(newStatus ? 'تفعيل الطبيب' : 'تعطيل الطبيب'),

          content: Text(
            newStatus
                ? 'هل أنت متأكد من تفعيل هذا الطبيب؟'
                : 'هل أنت متأكد من تعطيل هذا الطبيب؟ '
                'لن يتمكن المرضى من حجز مواعيد جديدة.',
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
      await service.updateDoctorStatus(
        doctorId: doctor.id,
        isActive: newStatus,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'تم تفعيل الطبيب بنجاح'
                : 'تم تعطيل الطبيب بنجاح',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('فشل تحديث حالة الطبيب'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}