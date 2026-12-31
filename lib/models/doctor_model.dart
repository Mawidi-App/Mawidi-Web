class DoctorModel {
  final String id;
  final String clinicId;
  final String name;
  final String specialty;
  final double consultationFee;
  final String phone;
  final bool isActive;
  final String? photoUrl;

  DoctorModel({
    required this.id,
    required this.clinicId,
    required this.name,
    required this.specialty,
    required this.consultationFee,
    required this.phone,
    required this.isActive,
    this.photoUrl,
  });

  factory DoctorModel.fromMap(String id, Map<String, dynamic> map) {
    return DoctorModel(
      id: id,
      clinicId: map['clinicId'] ?? '',
      name: map['name'] ?? '',
      specialty: map['specialty'] ?? '',
      consultationFee: (map['consultationFee'] as num?)?.toDouble() ?? 0,
      phone: map['phone'] ?? '',
      isActive: map['isActive'] ?? false,
      photoUrl: map['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clinicId': clinicId,
      'name': name,
      'specialty': specialty,
      'consultationFee': consultationFee,
      'phone': phone,
      'isActive': isActive,
      'photoUrl': photoUrl,
    };
  }

  DoctorModel copyWith({
    String? name,
    String? specialty,
    double? consultationFee,
    String? phone,
    bool? isActive,
    String? photoUrl,
  }) {
    return DoctorModel(
      id: id,
      clinicId: clinicId,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      consultationFee: consultationFee ?? this.consultationFee,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
