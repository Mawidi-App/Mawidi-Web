import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:mawidi_web/screens/auth/login_screen.dart';
import 'package:mawidi_web/services/auth_service.dart';
void main() {
  testWidgets('Login screen validation', (tester) async {
    // Arrange
    final service = AuthService(
      auth: MockFirebaseAuth(),
      firestore: FakeFirebaseFirestore(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(authService: service),
      ),
    );

    // Assert
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Sign In'), findsOneWidget);

    // Act
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Act
    await tester.enterText(
      find.byType(TextFormField).first,
      'admin',
    );
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('Password is hidden by default', (tester) async {
    // Arrange
    final service = AuthService(
      auth: MockFirebaseAuth(),
      firestore: FakeFirebaseFirestore(),
    );

    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(authService: service),
      ),
    );

    final passwordField = tester.widget<EditableText>(
      find.byType(EditableText).last,
    );

    // Assert
    expect(passwordField.obscureText, true);
  });
}