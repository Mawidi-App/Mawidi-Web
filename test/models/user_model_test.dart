
import 'package:flutter_test/flutter_test.dart';
import 'package:mawidi_web/models/user_model.dart';

void main() {
  group('UserModel Tests', () {
    test('Should create user from Firestore data', () {
      // Arrange
      final data = {
        'email': 'admin@mawidi.com',
        'role': 'platform_admin',
        'isActive': true,
      };

      // Act
      final user = UserModel.fromMap('admin123', data);

      // Assert
      expect(user.uid, 'admin123');
      expect(user.email, 'admin@mawidi.com');
      expect(user.role, 'platform_admin');
      expect(user.isActive, true);
    });

    test('Should identify platform admin correctly', () {
      // Arrange
      final data = {
        'role': 'platform_admin',
        'isActive': true,
      };

      // Act
      final user = UserModel.fromMap('admin123', data);

      // Assert
      expect(user.isAdmin, true);
    });

    test('Should reject patient as platform admin', () {
      // Arrange
      final data = {
        'role': 'patient',
        'isActive': true,
      };

      // Act
      final user = UserModel.fromMap('patient123', data);

      // Assert
      expect(user.isAdmin, false);
    });

    test('Should reject clinic manager as platform admin', () {
      // Arrange
      final data = {
        'role': 'clinic_admin',
        'isActive': true,
      };

      // Act
      final user = UserModel.fromMap('clinic123', data);

      // Assert
      expect(user.isAdmin, false);
    });

    test('Should identify inactive account', () {
      // Arrange
      final data = {
        'role': 'platform_admin',
        'isActive': false,
      };

      // Act
      final user = UserModel.fromMap('admin123', data);

      // Assert
      expect(user.isActive, false);
    });

    test('Should handle missing fields safely', () {
      // Arrange
      final data = <String, dynamic>{};

      // Act
      final user = UserModel.fromMap('user123', data);

      // Assert
      expect(user.email, '');
      expect(user.role, '');
      expect(user.isActive, false);
      expect(user.isAdmin, false);
    });
  });

  test('Should identify clinic manager correctly', () {
    // Arrange
    final data = {
      'role': 'clinic_admin',
      'isActive': true,
    };

    // Act
    final user = UserModel.fromMap('clinic123', data);

    // Assert
    expect(user.isClinicAdmin, true);
  });

  test('Should allow active clinic manager to access web', () {
    // Arrange
    final data = {
      'role': 'clinic_admin',
      'isActive': true,
    };

    // Act
    final user = UserModel.fromMap('clinic123', data);

    // Assert
    expect(user.canAccessWeb, true);
  });

  test('Should allow active platform admin to access web', () {
    // Arrange
    final data = {
      'role': 'platform_admin',
      'isActive': true,
    };

    // Act
    final user = UserModel.fromMap('admin123', data);

    // Assert
    expect(user.canAccessWeb, true);
  });

  test('Should deny inactive clinic manager web access', () {
    // Arrange
    final data = {
      'role': 'clinic_admin',
      'isActive': false,
    };

    // Act
    final user = UserModel.fromMap('clinic123', data);

    // Assert
    expect(user.canAccessWeb, false);
  });

  test('Should deny inactive platform admin web access', () {
    // Arrange
    final data = {
      'role': 'platform_admin',
      'isActive': false,
    };

    // Act
    final user = UserModel.fromMap('admin123', data);

    // Assert
    expect(user.canAccessWeb, false);
  });

  test('Should deny patient web access', () {
    // Arrange
    final data = {
      'role': 'patient',
      'isActive': true,
    };

    // Act
    final user = UserModel.fromMap('patient123', data);

    // Assert
    expect(user.isClinicAdmin, false);
    expect(user.canAccessWeb, false);
  });

  test('Should deny web access for unknown role', () {
    // Arrange
    final data = {
      'role': 'unknown',
      'isActive': true,
    };

    // Act
    final user = UserModel.fromMap('user123', data);

    // Assert
    expect(user.canAccessWeb, false);
  });
}
