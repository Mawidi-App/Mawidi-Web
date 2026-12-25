import 'package:flutter/material.dart';

import '../../../models/appointment_slot_model.dart';
import '../../../services/schedule_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/schedule_date_utils.dart';

// Date navigator + the color-coded slot grid for the selected day
class AppointmentSlotsSection extends StatelessWidget {
  final String doctorId;
  final DateTime selectedDate;
  final ScheduleService scheduleService;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onPickDate;

  const AppointmentSlotsSection({
    super.key,
    required this.doctorId,
    required this.selectedDate,
    required this.scheduleService,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onPickDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [_buildHeader(), Expanded(child: _buildSlotsList(context))],
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: AppColors.primary),
            onPressed: onPreviousDay,
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onPickDate,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    const Text(
                      'Appointment Slots',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          scheduleFormattedDate(selectedDate),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: AppColors.primary),
            onPressed: onNextDay,
          ),
        ],
      ),
    );
  }

  Widget _buildSlotsList(BuildContext context) {
    return StreamBuilder<List<AppointmentSlotModel>>(
      stream: scheduleService.getSlotsByDoctorAndDate(
        doctorId: doctorId,
        date: scheduleDateKey(selectedDate),
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Failed to load slots'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final slots = snapshot.data!;

        if (slots.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.event_note_outlined,
                  size: 56,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 12),
                Text(
                  'No slots for this day',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Tap "Add Slot" to create one',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: slots
                .map(
                  (slot) => _SlotCard(
                    slot: slot,
                    scheduleService: scheduleService,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}

class _SlotCard extends StatelessWidget {
  final AppointmentSlotModel slot;
  final ScheduleService scheduleService;

  const _SlotCard({required this.slot, required this.scheduleService});

  @override
  Widget build(BuildContext context) {
    final Color tint;
    final Color border;
    final Color accent;
    final String label;
    final IconData icon;

    if (slot.isBooked) {
      tint = AppColors.secondary;
      border = AppColors.primary;
      accent = AppColors.primaryDark;
      label = 'Booked';
      icon = Icons.lock_outline;
    } else if (!slot.isAvailable) {
      tint = Colors.grey.shade100;
      border = AppColors.border;
      accent = AppColors.textSecondary;
      label = 'Unavailable';
      icon = Icons.block;
    } else {
      tint = Colors.green.shade50;
      border = Colors.green.shade200;
      accent = AppColors.success;
      label = 'Available';
      icon = Icons.check_circle_outline;
    }

    return Container(
      width: 168,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 18, color: accent),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, size: 18, color: accent),
                onSelected: (value) => _handleAction(context, value),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(
                      slot.isAvailable ? 'Mark unavailable' : 'Mark available',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Remove slot'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${displayTime(slot.startTime)} - ${displayTime(slot.endTime)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, String action) async {
    if (action == 'toggle') {
      await scheduleService.updateSlotAvailability(
        slotId: slot.id,
        isAvailable: !slot.isAvailable,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Slot'),
        content: const Text(
          'Are you sure you want to remove this appointment slot?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await scheduleService.deleteSlot(slot.id);
    } catch (e) {
      if (!context.mounted) return;

      final message = e is StateError ? e.message : 'Failed to remove slot';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }
}
