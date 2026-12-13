
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:mawidi_web/services/auth_service.dart';

void main() {
  group('AuthService Tests', () {
    late MockFirebaseAuth auth;
    late FakeFirebaseFirestore firestore;
    late AuthService service;

    const uid = 'user123';
    const email = 'test@mawidi.com';
    const password = 'Test123456';

    setUp(() {
      auth = MockFirebaseAuth(
        mockUser: MockUser(
          uid: uid,
          email: email,
        ),
      );

      firestore = FakeFirebaseFirestore();

      service = AuthService(
        auth: auth,
        firestore: firestore,
      );
    });

    test('Active clinic manager login successfully', () async {
      // Arrange
      await firestore.collection('users').doc(uid).set({
        'email': email,
        'role': 'clinic_admin',
        'isActive': true,
      });

      // Act
      final user = await service.login(email, password);

      // Assert
      expect(user.isClinicAdmin, true);
      expect(user.canAccessWeb, true);
      expect(auth.currentUser, isNotNull);
    });

    test('Active platform admin login successfully', () async {
      // Arrange
      await firestore.collection('users').doc(uid).set({
        'email': email,
        'role': 'platform_admin',
        'isActive': true,
      });

      // Act
      final user = await service.login(email, password);

      // Assert
      expect(user.isAdmin, true);
      expect(user.canAccessWeb, true);
      expect(auth.currentUser, isNotNull);
    });

    test('Reject inactive clinic manager', () async {
      // Arrange
      await firestore.collection('users').doc(uid).set({
        'email': email,
        'role': 'clinic_admin',
        'isActive': false,
      });

      // Act & Assert
      await expectLater(
        service.login(email, password),
        throwsA(
          isA<Exception>().having(
                (e) => e.toString(),
            'message',
            contains('Account is inactive'),
          ),
        ),
      );

      expect(auth.currentUser, isNull);
    });

    test('Reject patient login', () async {
      // Arrange
      await firestore.collection('users').doc(uid).set({
        'email': email,
        'role': 'patient',
        'isActive': true,
      });

      // Act & Assert
      await expectLater(
        service.login(email, password),
        throwsA(
          isA<Exception>().having(
                (e) => e.toString(),
            'message',
            contains('Access denied'),
          ),
        ),
      );

      expect(auth.currentUser, isNull);
    });

    test('Reject user with missing Firestore document', () async {
      // Arrange
      // No user document is created.

      // Act & Assert
      await expectLater(
        service.login(email, password),
        throwsA(
          isA<Exception>().having(
                (e) => e.toString(),
            'message',
            contains('User data not found'),
          ),
        ),
      );

      expect(auth.currentUser, isNull);
    });

    test('Logout successfully', () async {
      // Arrange
      final signedInAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(
          uid: uid,
          email: email,
        ),
      );

      final logoutService = AuthService(
        auth: signedInAuth,
        firestore: firestore,
      );

      // Act
      await logoutService.logout();

      // Assert
      expect(signedInAuth.currentUser, isNull);
    });
  });
}