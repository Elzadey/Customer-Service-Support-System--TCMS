
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Customer Registration
  Future<void> registerCustomer({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Unable to create account.');
    }

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phoneNumber': phoneNumber.trim(),
        'role': 'Customer',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Sign out so the customer can log in normally.
      await _auth.signOut();
    } catch (e) {
      // Clean up the newly created Firebase Auth account
      // if saving the profile fails.
      try {
        await user.delete();
      } catch (_) {}

      rethrow;
    }
  }

  // Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String expectedRole,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Unable to sign in.');
    }

    final userDoc = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    if (!userDoc.exists) {
      await _auth.signOut();
      throw Exception('User profile was not found.');
    }

    final userData = userDoc.data()!;
    final role = userData['role'] as String?;

    if (role != expectedRole) {
      await _auth.signOut();
      throw Exception(
        'This account does not match the selected account type.',
      );
    }

    return {
      ...userData,
      'uid': user.uid,
      'email': user.email,
    };
  }

  // Password Reset
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}
