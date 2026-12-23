import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:mawidi_web/models/doctor_model.dart';
import 'package:mawidi_web/services/doctor_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late DoctorService service;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = DoctorService(firestore: firestore);
  });

  group('DoctorService Tests', () {
    test('Add doctor saves data and sets active', () async {
      // Arrange & Act
      final id = await service.addDoctor(
        clinicId: 'clinic1',
        name: '  Dr. Ahmad  ',
        specialty: 'Cardiology',
        consultationFee: 50,
        phone: '0591234567',
      );

      // Assert
      final doc = await firestore.collection('doctors').doc(id).get();

      expect(doc.exists, true);
      expect(doc.data()!['name'], 'Dr. Ahmad');
      expect(doc.data()!['clinicId'], 'clinic1');
      expect(doc.data()!['isActive'], true);
    });

    test('Get doctors returns only doctors of the same clinic', () async {
      await service.addDoctor(
        clinicId: 'clinic1',
        name: 'Dr. Ahmad',
        specialty: 'Cardiology',
        consultationFee: 50,
        phone: '0591234567',
      );
      await service.addDoctor(
        clinicId: 'clinic2',
        name: 'Dr. Sara',
        specialty: 'Pediatrics',
        consultationFee: 40,
        phone: '0599876543',
      );

      final doctors = await service.getDoctorsByClinic('clinic1').first;

      expect(doctors.length, 1);
      expect(doctors.first.name, 'Dr. Ahmad');
    });

    test('Update doctor information', () async {
      final id = await service.addDoctor(
        clinicId: 'clinic1',
        name: 'Dr. Ahmad',
        specialty: 'Cardiology',
        consultationFee: 50,
        phone: '0591234567',
      );

      final doctor = (await service.getDoctorById(id))!;

      await service.updateDoctor(
        doctor.copyWith(specialty: 'Neurology', consultationFee: 80),
      );

      final updated = await service.getDoctorById(id);

      expect(updated!.specialty, 'Neurology');
      expect(updated.consultationFee, 80);
    });

    test('Deactivated doctor is hidden from active doctors', () async {
      final id = await service.addDoctor(
        clinicId: 'clinic1',
        name: 'Dr. Ahmad',
        specialty: 'Cardiology',
        consultationFee: 50,
        phone: '0591234567',
      );

      await service.updateDoctorStatus(doctorId: id, isActive: false);

      final active = await service.getActiveDoctorsByClinic('clinic1').first;
      final doctor = await service.getDoctorById(id);

      expect(active, isEmpty);
      expect(doctor!.isActive, false);
    });

    test('Reactivate doctor', () async {
      final id = await service.addDoctor(
        clinicId: 'clinic1',
        name: 'Dr. Ahmad',
        specialty: 'Cardiology',
        consultationFee: 50,
        phone: '0591234567',
      );

      await service.updateDoctorStatus(doctorId: id, isActive: false);
      await service.updateDoctorStatus(doctorId: id, isActive: true);

      final active = await service.getActiveDoctorsByClinic('clinic1').first;

      expect(active.length, 1);
    });

    test('Return null for missing doctor', () async {
      final result = await service.getDoctorById('missing');

      expect(result, isNull);
    });

    test('DoctorModel fromMap handles int fee', () {
      final doctor = DoctorModel.fromMap('d1', {
        'clinicId': 'c1',
        'name': 'Dr. A',
        'specialty': 'ENT',
        'consultationFee': 30,
        'phone': '0591111111',
        'isActive': true,
      });

      expect(doctor.consultationFee, 30.0);
    });
  });
}