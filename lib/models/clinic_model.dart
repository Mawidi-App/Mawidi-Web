class ClinicModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String managerId;
  final bool isActive;

  ClinicModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.managerId,
    required this.isActive,
  });

  factory ClinicModel.fromMap(String id, Map<String, dynamic> map) {
    return ClinicModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      managerId: map['managerId'] ?? '',
      isActive: map['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'managerId': managerId,
      'isActive': isActive,
    };
  }
}
