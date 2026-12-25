import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:mawidi_web/models/working_hours_model.dart';
import 'package:mawidi_web/services/schedule_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late ScheduleService service;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = ScheduleService(firestore: firestore);
  });

  group('Working Hours', () {
    test('Returns 7 default (non-working) days when none are saved', () async {
      // Act
      final days = await service
          .getWorkingHours(doctorId: 'doc1', clinicId: 'clinic1')
          .first;

      // Assert
      expect(days.length, 7);
      expect(days.every((d) => d.isWorkingDay == false), true);
    });

    test('Saves a working day with valid hours', () async {
      // Arrange
      final hours = WorkingHoursModel.defaultFor(
        doctorId: 'doc1',
        clinicId: 'clinic1',
        dayOfWeek: 0,
      ).copyWith(isWorkingDay: true, startTime: '09:00', endTime: '17:00');

      // Act
      await service.saveWorkingHours(hours);
      final days = await service
          .getWorkingHours(doctorId: 'doc1', clinicId: 'clinic1')
          .first;

      // Assert
      final sunday = days.firstWhere((d) => d.dayOfWeek == 0);
      expect(sunday.isWorkingDay, true);
      expect(sunday.startTime, '09:00');
    });

    test('Rejects working hours where start is after end', () async {
      final hours = WorkingHoursModel.defaultFor(
        doctorId: 'doc1',
        clinicId: 'clinic1',
        dayOfWeek: 1,
      ).copyWith(isWorkingDay: true, startTime: '17:00', endTime: '09:00');

      expect(() => service.saveWorkingHours(hours), throwsArgumentError);
    });

    test('Rejects working hours where start equals end', () async {
      final hours = WorkingHoursModel.defaultFor(
        doctorId: 'doc1',
        clinicId: 'clinic1',
        dayOfWeek: 1,
      ).copyWith(isWorkingDay: true, startTime: '09:00', endTime: '09:00');

      expect(() => service.saveWorkingHours(hours), throwsArgumentError);
    });
  });

  group('Appointment Slots', () {
    test('Adds a valid slot', () async {
      await service.addSlot(
        clinicId: 'clinic1',
        doctorId: 'doc1',
        date: '2027-01-10',
        startTime: '09:00',
        endTime: '09:30',
      );

      final slots = await service
          .getSlotsByDoctorAndDate(doctorId: 'doc1', date: '2027-01-10')
          .first;

      expect(slots.length, 1);
      expect(slots.first.isAvailable, true);
      expect(slots.first.isBooked, false);
    });

    test('Rejects an overlapping slot for the same doctor and date', () async {
      await service.addSlot(
        clinicId: 'clinic1',
        doctorId: 'doc1',
        date: '2027-01-10',
        startTime: '09:00',
        endTime: '09:30',
      );

      expect(
            () => service.addSlot(
          clinicId: 'clinic1',
          doctorId: 'doc1',
          date: '2027-01-10',
          startTime: '09:15',
          endTime: '09:45',
        ),
        throwsStateError,
      );
    });

    test('Allows back-to-back slots that do not overlap', () async {
      await service.addSlot(
        clinicId: 'clinic1',
        doctorId: 'doc1',
        date: '2027-01-10',
        startTime: '09:00',
        endTime: '09:30',
      );
      await service.addSlot(
        clinicId: 'clinic1',
        doctorId: 'doc1',
        date: '2027-01-10',
        startTime: '09:30',
        endTime: '10:00',
      );

      final slots = await service
          .getSlotsByDoctorAndDate(doctorId: 'doc1', date: '2027-01-10')
          .first;

      expect(slots.length, 2);
    });

    test('Marks a slot unavailable', () async {
      await service.addSlot(
        clinicId: 'clinic1',
        doctorId: 'doc1',
        date: '2027-01-10',
        startTime: '09:00',
        endTime: '09:30',
      );

      final before = await service
          .getSlotsByDoctorAndDate(doctorId: 'doc1', date: '2027-01-10')
          .first;

      await service.updateSlotAvailability(
        slotId: before.first.id,
        isAvailable: false,
      );

      final after = await service
          .getSlotsByDoctorAndDate(doctorId: 'doc1', date: '2027-01-10')
          .first;

      expect(after.first.isAvailable, false);
    });

    test('Deletes a slot with no booking', () async {
      await service.addSlot(
        clinicId: 'clinic1',
        doctorId: 'doc1',
        date: '2027-01-10',
        startTime: '09:00',
        endTime: '09:30',
      );

      final slots = await service
          .getSlotsByDoctorAndDate(doctorId: 'doc1', date: '2027-01-10')
          .first;

      await service.deleteSlot(slots.first.id);

      final after = await service
          .getSlotsByDoctorAndDate(doctorId: 'doc1', date: '2027-01-10')
          .first;

      expect(after, isEmpty);
    });

    test('Prevents deleting a slot with an active booking', () async {
      await service.addSlot(
        clinicId: 'clinic1',
        doctorId: 'doc1',
        date: '2027-01-10',
        startTime: '09:00',
        endTime: '09:30',
      );

      final slots = await service
          .getSlotsByDoctorAndDate(doctorId: 'doc1', date: '2027-01-10')
          .first;

      await firestore
          .collection('appointment_slots')
          .doc(slots.first.id)
          .update({'isBooked': true});

      expect(() => service.deleteSlot(slots.first.id), throwsStateError);
    });
  });
}