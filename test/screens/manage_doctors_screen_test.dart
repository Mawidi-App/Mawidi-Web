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

    expect(find.text('No doctors found'), findsOneWidget);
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
    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('Shows validation messages for empty form', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Doctor'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Add Doctor'));
    await tester.pumpAndSettle();

    expect(find.text('Doctor name is required'), findsOneWidget);
    expect(find.text('Specialty is required'), findsOneWidget);
    expect(find.text('Consultation fee is required'), findsOneWidget);
    expect(find.text('Phone number is required'), findsOneWidget);
  });
}