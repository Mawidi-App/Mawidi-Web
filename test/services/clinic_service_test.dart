import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:mawidi_web/models/clinic_model.dart';
import 'package:mawidi_web/services/clinic_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late ClinicService service;
  late ClinicModel clinic;

  setUp(() async {
    firestore = FakeFirebaseFirestore();

    service = ClinicService(firestore: firestore);

    clinic = ClinicModel(
      id: 'clinic1',
      name: 'Al Noor Clinic',
      email: 'clinic@example.com',
      phone: '0591234567',
      address: 'Gaza',
      managerId: 'manager1',
      isActive: true,
    );

    await firestore.collection('clinics').doc(clinic.id).set(clinic.toMap());

    await firestore.collection('users').doc(clinic.managerId).set({
      'email': clinic.email,
      'role': 'clinic_admin',
      'clinicId': clinic.id,
      'isActive': true,
    });
  });

  group('ClinicService Tests', () {
    test('Get all clinics', () async {
      final clinics = await service.getClinics().first;

      expect(clinics.length, 1);
      expect(clinics.first.name, 'Al Noor Clinic');
    });

    test('Get clinic by ID', () async {
      final result = await service.getClinicById('clinic1');

      expect(result, isNotNull);
      expect(result!.id, 'clinic1');
      expect(result.name, 'Al Noor Clinic');
    });

    test('Return null for missing clinic', () async {
      final result = await service.getClinicById('missing');

      expect(result, isNull);
    });

    test('Update clinic information', () async {
      final updatedClinic = ClinicModel(
        id: clinic.id,
        name: 'Updated Clinic',
        email: clinic.email,
        phone: '0599876543',
        address: 'Gaza City',
        managerId: clinic.managerId,
        isActive: clinic.isActive,
      );

      await service.updateClinic(updatedClinic);

      final result = await service.getClinicById(clinic.id);

      expect(result!.name, 'Updated Clinic');
      expect(result.phone, '0599876543');
      expect(result.address, 'Gaza City');
      expect(result.email, clinic.email);
      expect(result.managerId, clinic.managerId);
      expect(result.isActive, true);
    });

    test('Generate valid password', () {
      final password = service.generatePassword();

      expect(password.length, 16);

      expect(RegExp(r'^[A-Za-z0-9!@#%&*]+$').hasMatch(password), isTrue);
    });

    test('Save clinic and manager data', () async {
      await service.saveClinicAndManager(
        managerId: 'manager2',
        name: 'New Clinic',
        email: 'new@example.com',
        phone: '0591111111',
        address: 'Gaza',
      );

      final manager = await firestore.collection('users').doc('manager2').get();

      expect(manager.exists, isTrue);
      expect(manager.data()!['role'], 'clinic_admin');
      expect(manager.data()!['isActive'], true);

      final clinicId = manager.data()!['clinicId'] as String;

      final newClinic = await service.getClinicById(clinicId);

      expect(newClinic, isNotNull);
      expect(newClinic!.name, 'New Clinic');
      expect(newClinic.managerId, 'manager2');
      expect(newClinic.email, 'new@example.com');
      expect(newClinic.isActive, true);
    });

    test('Deactivate clinic and manager', () async {
      await service.updateClinicStatus(clinic: clinic, isActive: false);

      final updatedClinic = await service.getClinicById(clinic.id);

      final manager = await firestore
          .collection('users')
          .doc(clinic.managerId)
          .get();

      expect(updatedClinic!.isActive, false);
      expect(manager.data()!['isActive'], false);
    });

    test('Reactivate clinic and manager', () async {
      await service.updateClinicStatus(clinic: clinic, isActive: false);

      await service.updateClinicStatus(clinic: clinic, isActive: true);

      final updatedClinic = await service.getClinicById(clinic.id);

      final manager = await firestore
          .collection('users')
          .doc(clinic.managerId)
          .get();

      expect(updatedClinic!.isActive, true);
      expect(manager.data()!['isActive'], true);
    });

    test('Return empty list when no clinics exist', () async {
      await firestore.collection('clinics').doc(clinic.id).delete();

      final clinics = await service.getClinics().first;

      expect(clinics, isEmpty);
    });
  });
}
