class DoctorModel {
  final String id;
  final String clinicId;
  final String name;
  final String specialty;
  final double consultationFee;
  final String phone;
  final bool isActive;

  DoctorModel({
    required this.id,
    required this.clinicId,
    required this.name,
    required this.specialty,
    required this.consultationFee,
    required this.phone,
    required this.isActive,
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
    };
  }

  DoctorModel copyWith({
    String? name,
    String? specialty,
    double? consultationFee,
    String? phone,
    bool? isActive,
  }) {
    return DoctorModel(
      id: id,
      clinicId: clinicId,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      consultationFee: consultationFee ?? this.consultationFee,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
    );
  }
}
