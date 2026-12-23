import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/post_model.dart';

class ReportService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const List<String> reasons = [
    'Spam or fake post',
    'Wrong information',
    'Inappropriate content',
    'Food already finished',
  ];

  Future<String?> reportPost({
    required Post post,
    required String reason,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 'login-first';
    if (uid == post.postedBy) return 'own-post';

    final postRef = _db.collection('posts').doc(post.id);
    final reportRef = _db.collection('reports').doc('${post.id}_$uid');

    try {
      await _db.runTransaction((tx) async {
        final reportSnap = await tx.get(reportRef);
        if (reportSnap.exists) {
          throw Exception('already-reported');
        }

        final postSnap = await tx.get(postRef);
        if (!postSnap.exists) {
          throw Exception('post-missing');
        }

        final data = postSnap.data() as Map<String, dynamic>;
        final newCount = ((data['reportCount'] ?? 0) as int) + 1;
        final alreadyHidden = (data['isHidden'] ?? false) as bool;

        tx.set(reportRef, {
          'postId': post.id,
          'postTitle': post.title,
          'postImageUrl': post.imageUrl,
          'postOwnerId': post.postedBy,
          'reporterId': uid,
          'reason': reason,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });

        tx.update(postRef, {
          'reportCount': newCount,
          'isHidden': alreadyHidden || newCount >= 3,
        });
      });
      return null;
    } catch (e) {
      if (e.toString().contains('already-reported')) {
        return 'already-reported';
      }
      return 'report-failed';
    }
  }
}