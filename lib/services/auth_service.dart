import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  // تسجيل الدخول
  Future<UserModel> login(
      String email,
      String password,
      ) async {
    final credential =
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      final uid = credential.user!.uid;

      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (!doc.exists || doc.data() == null) {
        throw Exception('User data not found');
      }

      final user = UserModel.fromMap(
        uid,
        doc.data()!,
      );

      if (!user.isActive) {
        throw Exception('Account is inactive');
      }

      if (!user.canAccessWeb) {
        throw Exception('Access denied');
      }

      return user;
    } catch (e) {
      await _auth.signOut();
      rethrow;
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    await _auth.signOut();
  }
}