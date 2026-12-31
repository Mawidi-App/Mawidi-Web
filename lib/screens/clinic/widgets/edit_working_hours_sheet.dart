import 'package:flutter/material.dart';

import '../../../models/working_hours_model.dart';
import '../../../services/schedule_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/schedule_date_utils.dart';

// Bottom sheet opened by tapping a day pill in WorkingHoursSection
class EditWorkingHoursSheet extends StatefulWidget {
  final WorkingHoursModel hours;
  final ScheduleService scheduleService;

  const EditWorkingHoursSheet({
    super.key,
    required this.hours,
    required this.scheduleService,
  });

  @override
  State<EditWorkingHoursSheet> createState() => _EditWorkingHoursSheetState();
}

class _EditWorkingHoursSheetState extends State<EditWorkingHoursSheet> {
  bool _isWorkingDay = false;
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 17, minute: 0);

  @override
  void initState() {
    super.initState();
    _isWorkingDay = widget.hours.isWorkingDay;
    _start = parseTime(widget.hours.startTime);
    _end = parseTime(widget.hours.endTime);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            scheduleFullDayNames[widget.hours.dayOfWeek],
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: AppColors.primary,
            title: const Text('يوم عمل'),
            value: _isWorkingDay,
            onChanged: (value) => setState(() => _isWorkingDay = value),
          ),
          if (_isWorkingDay) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _timeButton(_start, (t) => setState(() => _start = t)),
                ),
                const SizedBox(width: 12),
                const Text('إلى'),
                const SizedBox(width: 12),
                Expanded(
                  child: _timeButton(_end, (t) => setState(() => _end = t)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(14),
            ),
            onPressed: _save,
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Widget _timeButton(TimeOfDay time, ValueChanged<TimeOfDay> onPicked) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.access_time),
      label: Text(formatTimeOfDay(time)),
      onPressed: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: time,
        );
        if (picked != null) onPicked(picked);
      },
    );
  }

  Future<void> _save() async {
    final updated = widget.hours.copyWith(
      isWorkingDay: _isWorkingDay,
      startTime: formatTimeOfDay(_start),
      endTime: formatTimeOfDay(_end),
    );

    try {
      await widget.scheduleService.saveWorkingHours(updated);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب أن يكون وقت البداية قبل وقت النهاية'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
