import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:mawidi_web/services/auth_service.dart';
void main() {
  test('Logout successfully', () async {
    // Arrange
    final auth = MockFirebaseAuth(signedIn: true);
    final firestore = FakeFirebaseFirestore();

    final service = AuthService(
      auth: auth,
      firestore: firestore,
    );

    // Act
    await service.logout();

    // Assert
    expect(auth.currentUser, isNull);
  });
}