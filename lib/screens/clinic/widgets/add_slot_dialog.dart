import 'package:flutter/material.dart';

import '../../../services/schedule_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/schedule_date_utils.dart';

// Dialog opened from the FAB on ManageScheduleScreen
class AddSlotDialog extends StatefulWidget {
  final String clinicId;
  final String doctorId;
  final DateTime date;
  final ScheduleService scheduleService;

  const AddSlotDialog({
    super.key,
    required this.clinicId,
    required this.doctorId,
    required this.date,
    required this.scheduleService,
  });

  @override
  State<AddSlotDialog> createState() => _AddSlotDialogState();
}

class _AddSlotDialogState extends State<AddSlotDialog> {
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 9, minute: 30);
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      title: const Text(
        'Add Appointment Slot',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(scheduleFormattedDate(widget.date)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _timeButton(_start, (t) => setState(() => _start = t)),
              ),
              const SizedBox(width: 12),
              const Text('to'),
              const SizedBox(width: 12),
              Expanded(
                child: _timeButton(_end, (t) => setState(() => _end = t)),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Add Slot'),
        ),
      ],
    );
  }

  Widget _timeButton(TimeOfDay time, ValueChanged<TimeOfDay> onPicked) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.access_time),
      label: Text(formatTimeOfDay(time)),
      onPressed: _isSaving
          ? null
          : () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: time,
              );
              if (picked != null) onPicked(picked);
            },
    );
  }

  Future<void> _submit() async {
    setState(() => _isSaving = true);

    try {
      await widget.scheduleService.addSlot(
        clinicId: widget.clinicId,
        doctorId: widget.doctorId,
        date: scheduleDateKey(widget.date),
        startTime: formatTimeOfDay(_start),
        endTime: formatTimeOfDay(_end),
      );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      final message = e is StateError
          ? e.message
          : e is ArgumentError
          ? e.message.toString()
          : 'Failed to add slot';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }
}
