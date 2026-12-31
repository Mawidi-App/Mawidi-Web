import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/doctor_model.dart';

class DoctorService {
  final FirebaseFirestore _firestore;

  DoctorService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _doctors =>
      _firestore.collection('doctors');

  // Get doctors of a specific clinic
  Stream<List<DoctorModel>> getDoctorsByClinic(String clinicId) {
    return _doctors
        .where('clinicId', isEqualTo: clinicId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => DoctorModel.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  // Get active doctors only (visible to patients)
  Stream<List<DoctorModel>> getActiveDoctorsByClinic(String clinicId) {
    return _doctors
        .where('clinicId', isEqualTo: clinicId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => DoctorModel.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  // Get doctor by ID
  Future<DoctorModel?> getDoctorById(String id) async {
    final doc = await _doctors.doc(id).get();

    if (!doc.exists) return null;

    return DoctorModel.fromMap(doc.id, doc.data()!);
  }

  // Add new doctor
  Future<String> addDoctor({
    required String clinicId,
    required String name,
    required String specialty,
    required double consultationFee,
    required String phone,
    String? photoUrl,
  }) async {
    final doctorRef = _doctors.doc();

    final doctor = DoctorModel(
      id: doctorRef.id,
      clinicId: clinicId,
      name: name.trim(),
      specialty: specialty,
      consultationFee: consultationFee,
      phone: phone.trim(),
      isActive: true,
      photoUrl: photoUrl,
    );

    await doctorRef.set(doctor.toMap());

    return doctorRef.id;
  }

  // Update doctor information
  Future<void> updateDoctor(DoctorModel doctor) async {
    await _doctors.doc(doctor.id).update({
      'name': doctor.name.trim(),
      'specialty': doctor.specialty,
      'consultationFee': doctor.consultationFee,
      'phone': doctor.phone.trim(),
      'photoUrl': doctor.photoUrl,
    });
  }

  // Activate or deactivate doctor
  Future<void> updateDoctorStatus({
    required String doctorId,
    required bool isActive,
  }) async {
    await _doctors.doc(doctorId).update({'isActive': isActive});
  }
}
