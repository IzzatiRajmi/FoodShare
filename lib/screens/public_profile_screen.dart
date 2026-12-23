import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_helpers.dart';
import '../models/post_model.dart';
import '../services/rating_service.dart';
import '../widgets/post_card.dart';

Widget _starRow(double value, {double size = 18}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (i) {
      IconData icon;
      if (value >= i + 1) {
        icon = Icons.star;
      } else if (value >= i + 0.5) {
        icon = Icons.star_half;
      } else {
        icon = Icons.star_border;
      }
      return Icon(icon, size: size, color: Colors.amber[700]);
    }),
  );
}

class PublicProfileScreen extends StatelessWidget {
  final String userId;

  const PublicProfileScreen({super.key, required this.userId});

  bool get _isMe => FirebaseAuth.instance.currentUser?.uid == userId;

  int _millis(dynamic ts) => ts is Timestamp ? ts.millisecondsSinceEpoch : 0;

  void _openRateSheet(BuildContext context, Map<String, dynamic>? mine) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _RateSheet(
        posterId: userId,
        hasExisting: mine != null,
        existingStars: ((mine?['stars'] ?? 0) as num).toInt(),
        existingComment: (mine?['comment'] ?? '').toString(),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _reviewTile(Map<String, dynamic> r) {
    final stars = ((r['stars'] ?? 0) as num).toDouble();
    final comment = (r['comment'] ?? '').toString();

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _starRow(stars, size: 14),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  (r['raterName'] ?? 'User').toString(),
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (comment.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(comment),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(t.profileTitle),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('publicProfiles')
            .doc(userId)
            .get(),
        builder: (context, profileSnap) {
          if (profileSnap.connectionState != ConnectionState.done) {
            return Center(
              child: CircularProgressIndicator(color: Colors.green),
            );
          }

          final profile = profileSnap.data?.data() as Map<String, dynamic>?;
          if (profile == null) {
            return Center(
              child: Text(
                t.profileUnavailable,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final name = (profile['name'] ?? '').toString();
          final username = (profile['username'] ?? '').toString();

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('ratings')
                .where('posterId', isEqualTo: userId)
                .snapshots(),
            builder: (context, ratingSnap) {
              final ratings = (ratingSnap.data?.docs ?? [])
                  .map((d) => d.data() as Map<String, dynamic>)
                  .toList();

              double total = 0;
              for (final r in ratings) {
                total += ((r['stars'] ?? 0) as num).toDouble();
              }
              final average = ratings.isEmpty ? 0.0 : total / ratings.length;

              final myUid = FirebaseAuth.instance.currentUser?.uid;
              Map<String, dynamic>? mine;
              for (final r in ratings) {
                if (r['raterId'] == myUid) mine = r;
              }

              ratings.sort(
                (a, b) =>
                    _millis(b['updatedAt']).compareTo(_millis(a['updatedAt'])),
              );

              return ListView(
                padding: EdgeInsets.all(16),
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.green[100],
                          child:
                              Icon(Icons.person, size: 36, color: Colors.green),
                        ),
                        SizedBox(height: 12),
                        Text(
                          name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        if (username.isNotEmpty)
                          Text(
                            '@$username',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                        SizedBox(height: 12),
                        _starRow(average, size: 26),
                        SizedBox(height: 4),
                        Text(
                          ratings.isEmpty
                              ? t.noRatingsYet
                              : t.ratingSummary(
                                  average.toStringAsFixed(1),
                                  ratings.length,
                                ),
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                        if (!_isMe) ...[
                          SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon:
                                  Icon(Icons.star_outline, color: Colors.white),
                              label: Text(
                                mine == null ? t.rateUser : t.editMyRating,
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                              onPressed: () => _openRateSheet(context, mine),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: 20),
                  _sectionTitle(t.reviewsTitle(ratings.length)),
                  if (ratings.isEmpty)
                    Text(t.noReviewsYet, style: TextStyle(color: Colors.grey))
                  else
                    ...ratings.take(20).map(_reviewTile),

                  SizedBox(height: 20),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('posts')
                        .where('postedBy', isEqualTo: userId)
                        .snapshots(),
                    builder: (context, postSnap) {
                      final posts = (postSnap.data?.docs ?? [])
                          .map((d) => Post.fromFirestore(d))
                          .where((p) =>
                              !p.isHidden && p.effectiveStatus != 'Finished')
                          .toList();
                      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(t.activePostsTitle(posts.length)),
                          if (posts.isEmpty)
                            Text(
                              t.noActivePosts,
                              style: TextStyle(color: Colors.grey),
                            )
                          else
                            ...posts.map((p) => PostCard(post: p)),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _RateSheet extends StatefulWidget {
  final String posterId;
  final bool hasExisting;
  final int existingStars;
  final String existingComment;

  const _RateSheet({
    required this.posterId,
    required this.hasExisting,
    required this.existingStars,
    required this.existingComment,
  });

  @override
  State<_RateSheet> createState() => _RateSheetState();
}

class _RateSheetState extends State<_RateSheet> {
  final RatingService _service = RatingService();
  late int _stars;
  late TextEditingController _commentController;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _stars = widget.existingStars;
    _commentController = TextEditingController(text: widget.existingComment);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context)!;

    if (_stars == 0) {
      setState(() => _error = t.tapStarFirst);
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final error = await _service.submitRating(
      posterId: widget.posterId,
      stars: _stars,
      comment: _commentController.text,
    );
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isSaving = false;
        _error = t.serviceError(error);
      });
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text(t.ratingSaved)));
  }

  Future<void> _remove() async {
    final t = AppLocalizations.of(context)!;

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final error = await _service.deleteMyRating(widget.posterId);
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isSaving = false;
        _error = t.serviceError(error);
      });
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text(t.ratingRemoved)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.rateUser,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              t.rateSheetSubtitle,
              style: TextStyle(color: Colors.grey[700]),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return IconButton(
                  iconSize: 38,
                  icon: Icon(
                    i < _stars ? Icons.star : Icons.star_border,
                    color: Colors.amber[700],
                  ),
                  onPressed: () => setState(() => _stars = i + 1),
                );
              }),
            ),
            TextField(
              controller: _commentController,
              maxLength: 200,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: t.commentHint,
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(_error!, style: TextStyle(color: Colors.red[700])),
              ),
            SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        t.saveRating,
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ),
            if (widget.hasExisting)
              Center(
                child: TextButton(
                  onPressed: _isSaving ? null : _remove,
                  child: Text(
                    t.removeMyRating,
                    style: TextStyle(color: Colors.red[700]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}