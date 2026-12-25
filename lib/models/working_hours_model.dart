class WorkingHoursModel {
  final String id;
  final String doctorId;
  final String clinicId;
  final int dayOfWeek; // 0 = Saturday ... 6 = Friday
  final bool isWorkingDay;
  final String startTime; // 'HH:mm'
  final String endTime; // 'HH:mm'

  const WorkingHoursModel({
    required this.id,
    required this.doctorId,
    required this.clinicId,
    required this.dayOfWeek,
    required this.isWorkingDay,
    required this.startTime,
    required this.endTime,
  });

  factory WorkingHoursModel.fromMap(String id, Map<String, dynamic> map) {
    return WorkingHoursModel(
      id: id,
      doctorId: map['doctorId'] ?? '',
      clinicId: map['clinicId'] ?? '',
      dayOfWeek: (map['dayOfWeek'] as num?)?.toInt() ?? 0,
      isWorkingDay: map['isWorkingDay'] ?? false,
      startTime: map['startTime'] ?? '09:00',
      endTime: map['endTime'] ?? '17:00',
    );
  }

  factory WorkingHoursModel.defaultFor({
    required String doctorId,
    required String clinicId,
    required int dayOfWeek,
  }) {
    return WorkingHoursModel(
      id: '${doctorId}_$dayOfWeek',
      doctorId: doctorId,
      clinicId: clinicId,
      dayOfWeek: dayOfWeek,
      isWorkingDay: false,
      startTime: '09:00',
      endTime: '17:00',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'doctorId': doctorId,
      'clinicId': clinicId,
      'dayOfWeek': dayOfWeek,
      'isWorkingDay': isWorkingDay,
      'startTime': startTime,
      'endTime': endTime,
    };
  }

  WorkingHoursModel copyWith({
    bool? isWorkingDay,
    String? startTime,
    String? endTime,
  }) {
    return WorkingHoursModel(
      id: id,
      doctorId: doctorId,
      clinicId: clinicId,
      dayOfWeek: dayOfWeek,
      isWorkingDay: isWorkingDay ?? this.isWorkingDay,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}
