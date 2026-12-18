import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clinic_model.dart';

import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class ClinicService {
  final FirebaseFirestore _firestore;

  ClinicService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _clinics =>
      _firestore.collection('clinics');

  // Get all clinics
  Stream<List<ClinicModel>> getClinics() {
    return _clinics.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => ClinicModel.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  // Get clinic by ID
  Future<ClinicModel?> getClinicById(String id) async {
    final doc = await _clinics.doc(id).get();

    if (!doc.exists) return null;

    return ClinicModel.fromMap(doc.id, doc.data()!);
  }

  // Update clinic information
  Future<void> updateClinic(ClinicModel clinic) async {
    await _clinics.doc(clinic.id).update({
      'name': clinic.name,
      'phone': clinic.phone,
      'address': clinic.address,
    });
  }

  // Generate secure password
  String generatePassword() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
        'abcdefghijklmnopqrstuvwxyz'
        '0123456789'
        '!@#%&*';

    final random = Random.secure();

    return List.generate(16, (_) => chars[random.nextInt(chars.length)]).join();
  }

  // Save clinic and manager data
  Future<void> saveClinicAndManager({
    required String managerId,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final firestore = _firestore;
    final clinicRef = firestore.collection('clinics').doc();

    final managerRef = firestore.collection('users').doc(managerId);

    final clinic = ClinicModel(
      id: clinicRef.id,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      managerId: managerId,
      isActive: true,
    );

    final batch = firestore.batch();

    batch.set(managerRef, {
      'email': email.trim(),
      'role': 'clinic_admin',
      'isActive': true,
      'clinicId': clinicRef.id,
    });

    batch.set(clinicRef, clinic.toMap());

    await batch.commit();
  }

  Future<String> createClinic({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final password = generatePassword();

    final secondaryApp = await Firebase.initializeApp(
      name: 'clinicManagerCreation',
      options: Firebase.app().options,
    );

    final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

    User? manager;

    try {
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      manager = credential.user!;

      try {
        await saveClinicAndManager(
          managerId: manager.uid,
          name: name,
          email: email,
          phone: phone,
          address: address,
        );
      } catch (_) {
        // Roll back authentication account
        try {
          await manager.delete();
        } catch (_) {
          throw StateError(
            'Clinic creation failed and account cleanup failed.',
          );
        }

        rethrow;
      }

      return password;
    } finally {
      try {
        await secondaryAuth.signOut();
      } finally {
        await secondaryApp.delete();
      }
    }
  }

  // Activate or deactivate clinic and manager
  Future<void> updateClinicStatus({
    required ClinicModel clinic,
    required bool isActive,
  }) async {
    final clinicRef = _clinics.doc(clinic.id);

    final managerRef = _firestore.collection('users').doc(clinic.managerId);

    final batch = _firestore.batch();

    batch.update(clinicRef, {'isActive': isActive});

    batch.update(managerRef, {'isActive': isActive});

    await batch.commit();
  }
}
