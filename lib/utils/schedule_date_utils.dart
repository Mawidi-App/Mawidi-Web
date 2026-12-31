import 'package:flutter/material.dart';

// Week starts Saturday and ends Friday (matches WorkingHoursModel.dayOfWeek)
const scheduleDayNames = ['سبت', 'أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة'];

const scheduleFullDayNames = [
  'السبت',
  'الأحد',
  'الإثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
];

const _monthNames = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

// Firestore document key for a date, e.g. '2027-01-10'
String scheduleDateKey(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

// 'السبت، يناير 10'
String scheduleFormattedDate(DateTime date) {
  final weekday = scheduleFullDayNames[(date.weekday + 1) % 7];
  final month = _monthNames[date.month - 1];
  return '$weekday، $month ${date.day}';
}

String formatTimeOfDay(TimeOfDay time) {
  final h = time.hour.toString().padLeft(2, '0');
  final m = time.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

TimeOfDay parseTime(String hhmm) {
  final parts = hhmm.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

// '09:00' -> '9:00 ص'
String displayTime(String hhmm) {
  final parts = hhmm.split(':');
  final hour24 = int.parse(parts[0]);
  final minute = parts[1];
  final period = hour24 >= 12 ? 'م' : 'ص';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '$hour12:$minute $period';
}
