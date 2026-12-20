
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:mawidi_web/models/user_model.dart';
import 'package:mawidi_web/services/clinic_service.dart';
import 'package:mawidi_web/screens/clinic/clinic_profile_screen.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late ClinicService clinicService;

  const clinicId = 'clinic-1';

  final user = UserModel(
    uid: 'manager-1',
    email: 'manager@test.com',
    role: 'clinic_admin',
    isActive: true,
    clinicId: clinicId,
  );

  setUp(() {
    firestore = FakeFirebaseFirestore();
    clinicService = ClinicService(firestore: firestore);
  });

  Future<void> addClinic() async {
    await firestore.collection('clinics').doc(clinicId).set({
      'name': 'Al Noor Clinic',
      'email': 'clinic@test.com',
      'phone': '0599000000',
      'address': 'Gaza',
      'managerId': 'manager-1',
      'isActive': true,
    });
  }

  Future<void> openScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ClinicProfileScreen(
          user: user,
          clinicService: clinicService,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('ClinicProfileScreen Tests', () {
    testWidgets('displays clinic information', (tester) async {
      await addClinic();
      await openScreen(tester);

      expect(find.text('Clinic Profile'), findsOneWidget);
      expect(find.text('Manage Clinic Information'), findsOneWidget);

      final nameField =
      tester.widget<TextFormField>(find.byType(TextFormField).at(0));
      final phoneField =
      tester.widget<TextFormField>(find.byType(TextFormField).at(1));
      final addressField =
      tester.widget<TextFormField>(find.byType(TextFormField).at(2));

      expect(nameField.controller!.text, 'Al Noor Clinic');
      expect(phoneField.controller!.text, '0599000000');
      expect(addressField.controller!.text, 'Gaza');
    });

    testWidgets('shows validation errors for empty fields', (tester) async {
      await addClinic();
      await openScreen(tester);

      await tester.enterText(find.byType(TextFormField).at(0), '');
      await tester.enterText(find.byType(TextFormField).at(1), '');
      await tester.enterText(find.byType(TextFormField).at(2), '');

      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter clinic name.'), findsOneWidget);
      expect(find.text('Please enter phone number.'), findsOneWidget);
      expect(find.text('Please enter clinic address.'), findsOneWidget);
    });

    testWidgets('saves updated clinic information', (tester) async {
      await addClinic();
      await openScreen(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'New Clinic Name',
      );

      await tester.enterText(
        find.byType(TextFormField).at(1),
        '0598111111',
      );

      await tester.enterText(
        find.byType(TextFormField).at(2),
        'Khan Younis',
      );

      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      final updatedClinic =
      await firestore.collection('clinics').doc(clinicId).get();

      expect(updatedClinic.data()!['name'], 'New Clinic Name');
      expect(updatedClinic.data()!['phone'], '0598111111');
      expect(updatedClinic.data()!['address'], 'Khan Younis');

      // These fields must remain unchanged.
      expect(updatedClinic.data()!['email'], 'clinic@test.com');
      expect(updatedClinic.data()!['managerId'], 'manager-1');
      expect(updatedClinic.data()!['isActive'], true);

      expect(
        find.text('Clinic information updated successfully.'),
        findsOneWidget,
      );
    });

    testWidgets('shows error when clinic ID is missing', (tester) async {
      final userWithoutClinic = UserModel(
        uid: 'manager-2',
        email: 'manager2@test.com',
        role: 'clinic_admin',
        isActive: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ClinicProfileScreen(
            user: userWithoutClinic,
            clinicService: clinicService,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Clinic ID was not found.'), findsOneWidget);
    });
  });
}

