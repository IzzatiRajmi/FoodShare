import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<String?> register({
    required String name,
    required String username,
    required String phone,
    required String email,
    required String password,
  }) async {
    final usernameKey = username.toLowerCase();

    try {
      final taken =
          await _firestore.collection('usernames').doc(usernameKey).get();
      if (taken.exists) {
        return 'username-taken';
      }

      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = result.user!;

      try {
        final batch = _firestore.batch();
        batch.set(_firestore.collection('users').doc(user.uid), {
          'name': name,
          'username': username,
          'phone': phone,
          'email': email,
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
        batch.set(_firestore.collection('usernames').doc(usernameKey), {
          'uid': user.uid,
        });
        batch.set(_firestore.collection('publicProfiles').doc(user.uid), {
          'name': name,
          'username': username,
        });
        await batch.commit();
      } catch (e) {
        debugPrint('REGISTER SAVE ERROR: $e');
        await user.delete();
        return 'register-failed';
      }

      try {
        await user.sendEmailVerification();
      } catch (e) {
        debugPrint('VERIFICATION EMAIL ERROR: $e');
      }

      await _auth.signOut();
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('REGISTER AUTH ERROR: ${e.code}');
      return _mapAuthError(e.code);
    } catch (e) {
      debugPrint('REGISTER ERROR: $e');
      return 'unknown';
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } catch (e) {
      return 'unknown';
    }
  }

    Future<void> logout() async {
    await NotificationService.stop();
    await _auth.signOut();
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } catch (e) {
      return 'unknown';
    }
  }

  Future<bool> refreshAndCheckVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    await user.reload();

    final fresh = _auth.currentUser;
    if (fresh != null && fresh.emailVerified) {
      await fresh.getIdToken(true);
      return true;
    }
    return false;
  }

  Future<String?> resendVerificationEmail() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') return 'too-many-requests';
      return 'send-failed';
    } catch (e) {
      return 'send-failed';
    }
  }

  Future<void> ensurePublicProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final ref = _firestore.collection('publicProfiles').doc(user.uid);
      final existing = await ref.get();
      if (existing.exists) return;

      final profile = await _firestore.collection('users').doc(user.uid).get();
      final data = profile.data();
      if (data == null) return;

      await ref.set({
        'name': data['name'] ?? '',
        'username': data['username'] ?? '',
      });
    } catch (e) {
      debugPrint('ensurePublicProfile error: $e');
    }
  }

  String _mapAuthError(String code) {
    const known = <String>{
      'email-already-in-use',
      'invalid-email',
      'weak-password',
      'user-not-found',
      'wrong-password',
      'invalid-credential',
      'network-request-failed',
      'too-many-requests',
    };
    return known.contains(code) ? code : 'auth-failed';
  }
}