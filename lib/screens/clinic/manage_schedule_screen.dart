import 'package:flutter/material.dart';

import '../../models/doctor_model.dart';
import '../../services/schedule_service.dart';
import '../../utils/app_colors.dart';
import 'widgets/add_slot_dialog.dart';
import 'widgets/appointment_slots_section.dart';
import 'widgets/doctor_schedule_header.dart';
import 'widgets/working_hours_section.dart';

class ManageScheduleScreen extends StatefulWidget {
  final DoctorModel doctor;
  final ScheduleService? scheduleService;

  const ManageScheduleScreen({
    super.key,
    required this.doctor,
    this.scheduleService,
  });

  @override
  State<ManageScheduleScreen> createState() => _ManageScheduleScreenState();
}

class _ManageScheduleScreenState extends State<ManageScheduleScreen> {
  late final ScheduleService _service;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _service = widget.scheduleService ?? ScheduleService();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Doctor Schedule'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          DoctorScheduleHeader(doctor: widget.doctor),
          WorkingHoursSection(doctor: widget.doctor, scheduleService: _service),
          const SizedBox(height: 4),
          Expanded(
            child: AppointmentSlotsSection(
              doctorId: widget.doctor.id,
              selectedDate: _selectedDate,
              scheduleService: _service,
              onPreviousDay: () => setState(() {
                _selectedDate = _selectedDate.subtract(
                  const Duration(days: 1),
                );
              }),
              onNextDay: () => setState(() {
                _selectedDate = _selectedDate.add(const Duration(days: 1));
              }),
              onPickDate: _pickDate,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _openAddSlotDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Slot'),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _openAddSlotDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => AddSlotDialog(
        clinicId: widget.doctor.clinicId,
        doctorId: widget.doctor.id,
        date: _selectedDate,
        scheduleService: _service,
      ),
    );
  }
}
