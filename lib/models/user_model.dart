class UserModel {
  final String uid;
  final String email;
  final String role;
  final bool isActive;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.isActive,
  });

  factory UserModel.fromMap(
      String uid,
      Map<String, dynamic> data,
      ) {
    return UserModel(
      uid: uid,
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? '',
      isActive: data['isActive'] == true,
    );
  }

  bool get isAdmin => role == 'platform_admin';

  bool get isClinicAdmin => role == 'clinic_admin';

  bool get canAccessWeb => isActive && (isAdmin || isClinicAdmin);
}