import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RatingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String?> submitRating({
    required String posterId,
    required int stars,
    required String comment,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 'login-first';
    if (uid == posterId) return 'rate-self';
    if (stars < 1 || stars > 5) return 'choose-stars';

    try {
      final me = await _db.collection('publicProfiles').doc(uid).get();
      final raterName =
          (me.data()?['username'] ?? me.data()?['name'] ?? 'User').toString();

      await _db.collection('ratings').doc('${posterId}_$uid').set({
        'posterId': posterId,
        'raterId': uid,
        'raterName': raterName,
        'stars': stars,
        'comment': comment.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return null;
    } catch (e) {
      debugPrint('RATING ERROR: $e');
      return 'rating-failed';
    }
  }

  Future<String?> deleteMyRating(String posterId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 'login-first';

    try {
      await _db.collection('ratings').doc('${posterId}_$uid').delete();
      return null;
    } catch (e) {
      debugPrint('RATING DELETE ERROR: $e');
      return 'rating-remove-failed';
    }
  }
}