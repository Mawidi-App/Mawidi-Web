import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:mawidi_web/models/user_model.dart';
import 'package:mawidi_web/screens/clinic/manage_doctors_screen.dart';
import 'package:mawidi_web/services/doctor_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late DoctorService service;

  final user = UserModel(
    uid: 'manager1',
    email: 'clinic@example.com',
    role: 'clinic_admin',
    isActive: true,
    clinicId: 'clinic1',
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = DoctorService(firestore: firestore);
  });

  Widget buildScreen() {
    return MaterialApp(
      home: ManageDoctorsScreen(user: user, doctorService: service),
    );
  }

  testWidgets('Shows empty state when no doctors', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.text('لا يوجد أطباء'), findsOneWidget);
  });

  testWidgets('Shows clinic doctors in the list', (tester) async {
    await service.addDoctor(
      clinicId: 'clinic1',
      name: 'Dr. Ahmad',
      specialty: 'Cardiology',
      consultationFee: 50,
      phone: '0591234567',
    );

    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.text('Dr. Ahmad'), findsOneWidget);
    expect(find.text('نشط'), findsOneWidget);
  });

  testWidgets('Shows validation messages for empty form', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة طبيب'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'إضافة طبيب'));
    await tester.pumpAndSettle();

    expect(find.text('اسم الطبيب مطلوب'), findsOneWidget);
    expect(find.text('التخصص مطلوب'), findsOneWidget);
    expect(find.text('رسوم الكشف مطلوبة'), findsOneWidget);
    expect(find.text('رقم الهاتف مطلوب'), findsOneWidget);
  });
}