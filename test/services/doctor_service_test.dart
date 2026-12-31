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

    test('DoctorModel fromMap defaults photoUrl to null when missing', () {
      final doctor = DoctorModel.fromMap('d1', {
        'clinicId': 'c1',
        'name': 'Dr. A',
        'specialty': 'ENT',
        'consultationFee': 30,
        'phone': '0591111111',
        'isActive': true,
      });

      expect(doctor.photoUrl, isNull);
    });

    test('DoctorModel fromMap reads photoUrl when present', () {
      final doctor = DoctorModel.fromMap('d1', {
        'clinicId': 'c1',
        'name': 'Dr. A',
        'specialty': 'ENT',
        'consultationFee': 30,
        'phone': '0591111111',
        'isActive': true,
        'photoUrl': 'https://example.com/photo.jpg',
      });

      expect(doctor.photoUrl, 'https://example.com/photo.jpg');
    });

    test('DoctorModel toMap includes photoUrl', () {
      final doctor = DoctorModel(
        id: 'd1',
        clinicId: 'c1',
        name: 'Dr. A',
        specialty: 'ENT',
        consultationFee: 30,
        phone: '0591111111',
        isActive: true,
        photoUrl: 'https://example.com/photo.jpg',
      );

      expect(doctor.toMap()['photoUrl'], 'https://example.com/photo.jpg');
    });

    test('DoctorModel copyWith preserves photoUrl when not overridden', () {
      final doctor = DoctorModel(
        id: 'd1',
        clinicId: 'c1',
        name: 'Dr. A',
        specialty: 'ENT',
        consultationFee: 30,
        phone: '0591111111',
        isActive: true,
        photoUrl: 'https://example.com/photo.jpg',
      );

      final updated = doctor.copyWith(name: 'Dr. B');

      expect(updated.photoUrl, 'https://example.com/photo.jpg');
    });

    test('Add doctor persists photoUrl', () async {
      final id = await service.addDoctor(
        clinicId: 'clinic1',
        name: 'Dr. Ahmad',
        specialty: 'Cardiology',
        consultationFee: 50,
        phone: '0591234567',
        photoUrl: 'https://res.cloudinary.com/demo/photo.jpg',
      );

      final doctor = await service.getDoctorById(id);

      expect(doctor!.photoUrl, 'https://res.cloudinary.com/demo/photo.jpg');
    });

    test('Update doctor replaces photoUrl', () async {
      final id = await service.addDoctor(
        clinicId: 'clinic1',
        name: 'Dr. Ahmad',
        specialty: 'Cardiology',
        consultationFee: 50,
        phone: '0591234567',
        photoUrl: 'https://res.cloudinary.com/demo/old.jpg',
      );

      final doctor = (await service.getDoctorById(id))!;

      await service.updateDoctor(
        doctor.copyWith(photoUrl: 'https://res.cloudinary.com/demo/new.jpg'),
      );

      final updated = await service.getDoctorById(id);

      expect(updated!.photoUrl, 'https://res.cloudinary.com/demo/new.jpg');
    });
  });
}