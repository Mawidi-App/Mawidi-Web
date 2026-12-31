import 'package:flutter/material.dart';

import '../../../models/doctor_model.dart';
import '../../../models/working_hours_model.dart';
import '../../../services/schedule_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/schedule_date_utils.dart';
import 'edit_working_hours_sheet.dart';

// Horizontal strip of 7 day pills showing each day's working hours
class WorkingHoursSection extends StatelessWidget {
  final DoctorModel doctor;
  final ScheduleService scheduleService;

  const WorkingHoursSection({
    super.key,
    required this.doctor,
    required this.scheduleService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: StreamBuilder<List<WorkingHoursModel>>(
        stream: scheduleService.getWorkingHours(
          doctorId: doctor.id,
          clinicId: doctor.clinicId,
        ),
        builder: (context, snapshot) {
          final days = snapshot.data;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'ساعات العمل الأسبوعية',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 84,
                child: days == null
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: days.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) => _DayPill(
                          hours: days[index],
                          onTap: () => _edit(context, days[index]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _edit(BuildContext context, WorkingHoursModel hours) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditWorkingHoursSheet(
        hours: hours,
        scheduleService: scheduleService,
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  final WorkingHoursModel hours;
  final VoidCallback onTap;

  const _DayPill({required this.hours, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isWorking = hours.isWorkingDay;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 86,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isWorking ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isWorking ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isWorking ? Icons.event_available : Icons.event_busy,
              size: 18,
              color: isWorking ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Text(
              scheduleDayNames[hours.dayOfWeek],
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isWorking ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              isWorking ? '${hours.startTime}-${hours.endTime}' : 'عطلة',
              style: TextStyle(
                fontSize: 10,
                color: isWorking ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
