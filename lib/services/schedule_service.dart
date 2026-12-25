import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/working_hours_model.dart';
import '../models/appointment_slot_model.dart';

class ScheduleService {
  final FirebaseFirestore _firestore;

  ScheduleService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _workingHours =>
      _firestore.collection('working_hours');

  CollectionReference<Map<String, dynamic>> get _slots =>
      _firestore.collection('appointment_slots');

  int _toMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  bool _overlaps(int startA, int endA, int startB, int endB) {
    return startA < endB && endA > startB;
  }

  // ----- Working Hours -----

  // with a non-working default so the UI never has to handle nulls.
  Stream<List<WorkingHoursModel>> getWorkingHours({
    required String doctorId,
    required String clinicId,
  }) {
    return _workingHours
        .where('doctorId', isEqualTo: doctorId)
        .snapshots()
        .map((snapshot) {
      final byDay = <int, WorkingHoursModel>{
        for (final doc in snapshot.docs)
          WorkingHoursModel.fromMap(doc.id, doc.data()).dayOfWeek:
          WorkingHoursModel.fromMap(doc.id, doc.data()),
      };

      return List.generate(7, (day) {
        return byDay[day] ??
            WorkingHoursModel.defaultFor(
              doctorId: doctorId,
              clinicId: clinicId,
              dayOfWeek: day,
            );
      });
    });
  }

  // Create or update one day's working hours
  Future<void> saveWorkingHours(WorkingHoursModel hours) async {
    if (hours.isWorkingDay &&
        _toMinutes(hours.startTime) >= _toMinutes(hours.endTime)) {
      throw ArgumentError('Start time must be before end time');
    }

    await _workingHours.doc(hours.id).set(hours.toMap());
  }

  // ----- Appointment Slots -----

  Stream<List<AppointmentSlotModel>> getSlotsByDoctorAndDate({
    required String doctorId,
    required String date,
  }) {
    return _slots
        .where('doctorId', isEqualTo: doctorId)
        .where('date', isEqualTo: date)
        .snapshots()
        .map((snapshot) {
      final slots = snapshot.docs
          .map((doc) => AppointmentSlotModel.fromMap(doc.id, doc.data()))
          .toList();

      slots.sort(
            (a, b) =>
            _toMinutes(a.startTime).compareTo(_toMinutes(b.startTime)),
      );

      return slots;
    });
  }

  // Add a new slot; rejects overlaps with an existing slot on the same day
  Future<void> addSlot({
    required String clinicId,
    required String doctorId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    final newStart = _toMinutes(startTime);
    final newEnd = _toMinutes(endTime);

    if (newStart >= newEnd) {
      throw ArgumentError('Start time must be before end time');
    }

    final existing = await _slots
        .where('doctorId', isEqualTo: doctorId)
        .where('date', isEqualTo: date)
        .get();

    for (final doc in existing.docs) {
      final slot = AppointmentSlotModel.fromMap(doc.id, doc.data());

      if (_overlaps(
        newStart,
        newEnd,
        _toMinutes(slot.startTime),
        _toMinutes(slot.endTime),
      )) {
        throw StateError('This slot overlaps with an existing slot');
      }
    }

    final slotRef = _slots.doc();

    final slot = AppointmentSlotModel(
      id: slotRef.id,
      clinicId: clinicId,
      doctorId: doctorId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      isAvailable: true,
      isBooked: false,
    );

    await slotRef.set(slot.toMap());
  }

  // Mark available/unavailable; patients cannot book an unavailable slot
  Future<void> updateSlotAvailability({
    required String slotId,
    required bool isAvailable,
  }) async {
    await _slots.doc(slotId).update({'isAvailable': isAvailable});
  }

  // Remove a slot; blocked while it carries an active booking
  Future<void> deleteSlot(String slotId) async {
    final doc = await _slots.doc(slotId).get();

    if (!doc.exists) return;

    final slot = AppointmentSlotModel.fromMap(doc.id, doc.data()!);

    if (slot.isBooked) {
      throw StateError(
        'This slot has an active booking and cannot be removed',
      );
    }

    await _slots.doc(slotId).delete();
  }
}