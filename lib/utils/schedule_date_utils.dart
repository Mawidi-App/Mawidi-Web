import 'package:flutter/material.dart';

// Week starts Saturday and ends Friday (matches WorkingHoursModel.dayOfWeek)
const scheduleDayNames = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

const scheduleFullDayNames = [
  'Saturday',
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
];

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

// Firestore document key for a date, e.g. '2027-01-10'
String scheduleDateKey(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

// 'Saturday, January 10'
String scheduleFormattedDate(DateTime date) {
  final weekday = scheduleFullDayNames[(date.weekday + 1) % 7];
  final month = _monthNames[date.month - 1];
  return '$weekday, $month ${date.day}';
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

// '09:00' -> '9:00 AM'
String displayTime(String hhmm) {
  final parts = hhmm.split(':');
  final hour24 = int.parse(parts[0]);
  final minute = parts[1];
  final period = hour24 >= 12 ? 'PM' : 'AM';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '$hour12:$minute $period';
}
