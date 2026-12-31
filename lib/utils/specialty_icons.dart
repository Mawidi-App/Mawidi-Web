import 'package:flutter/material.dart';

IconData specialtyIcon(String specialty) {
  final s = specialty.trim();
  final lower = s.toLowerCase();

  if (s.contains('أسنان') || lower.contains('dent')) return Icons.mood;
  if (s.contains('أطفال') || lower.contains('pediatric')) return Icons.child_care;
  if (s.contains('باطن') || lower.contains('internal')) return Icons.monitor_heart_outlined;
  if (s.contains('أعصاب') || lower.contains('neuro')) return Icons.psychology_outlined;
  if (s.contains('قلب') || lower.contains('cardio')) return Icons.favorite_outline;
  if (s.contains('جلد') || lower.contains('dermat')) return Icons.face_retouching_natural;
  if (s.contains('عظام') || lower.contains('ortho')) return Icons.accessibility_new;
  if (s.contains('عيون') || lower.contains('ophthalm')) return Icons.remove_red_eye_outlined;
  if (s.contains('نسائية') || s.contains('توليد') || lower.contains('gynec')) {
    return Icons.pregnant_woman;
  }
  if (s.contains('أنف') || s.contains('أذن') || s.contains('حنجرة') || lower == 'ent') {
    return Icons.hearing;
  }
  if (s.contains('نفسية') || lower.contains('psychiat')) return Icons.self_improvement;
  if (s.contains('مسالك') || lower.contains('urolog')) return Icons.water_drop_outlined;

  return Icons.medical_services_outlined;
}
