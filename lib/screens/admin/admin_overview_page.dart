import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/post_model.dart';

class AdminOverviewPage extends StatelessWidget {
  final VoidCallback onOpenReports;

  const AdminOverviewPage({super.key, required this.onOpenReports});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('posts').snapshots(),
      builder: (context, postSnap) {
        if (postSnap.hasError) {
          return Center(child: Text('Could not load posts.'));
        }
        if (!postSnap.hasData) {
          return Center(
            child: CircularProgressIndicator(color: Colors.green),
          );
        }

        final posts =
            postSnap.data!.docs.map((d) => Post.fromFirestore(d)).toList();

        final hidden = posts.where((p) => p.isHidden).toList();
        final visible = posts.where((p) => !p.isHidden).toList();
        final active =
            visible.where((p) => p.effectiveStatus != 'Finished').length;
        final finished =
            visible.where((p) => p.effectiveStatus == 'Finished').length;
        final freeCount =
            posts.where((p) => p.category == 'Free Food').length;
        final discountCount =
            posts.where((p) => p.category == 'Discount Food').length;

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('reports')
              .where('status', isEqualTo: 'pending')
              .snapshots(),
          builder: (context, repSnap) {
            final pending = repSnap.data?.docs.length ?? 0;

            return ListView(
              padding: EdgeInsets.all(16),
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.0,
                  children: [
                    _statCard('Total posts', posts.length,
                        Icons.restaurant_menu, Colors.green),
                    _statCard('Active now', active,
                        Icons.check_circle_outline, Colors.teal),
                    _statCard('Finished', finished, Icons.history,
                        Colors.blueGrey),
                    _statCard('Pending reports', pending,
                        Icons.flag_outlined, Colors.red),
                  ],
                ),
                SizedBox(height: 15),
                _attentionCard(pending),
                SizedBox(height: 15),
                _sectionTitle('Posts by category'),
                Row(
                  children: [
                    Expanded(
                      child: _miniCard('Free Food', freeCount, Colors.green),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _miniCard(
                          'Discount Food', discountCount, Colors.orange),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                _sectionTitle('Hidden posts (${hidden.length})'),
                if (hidden.isEmpty)
                  Text(
                    'No hidden posts.',
                    style: TextStyle(color: Colors.grey),
                  )
                else
                  ...hidden.take(5).map(_hiddenTile),
              ],
            );
          },
        );
      },
    );
  }

  Widget _statCard(String label, int value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color),
          Text(
            '$value',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
        ],
      ),
    );
  }

  Widget _attentionCard(int pending) {
    final needsReview = pending > 0;
    final color = needsReview ? Colors.red : Colors.green;

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(
            needsReview ? Icons.warning_amber_rounded : Icons.check_circle,
            color: color,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              needsReview
                  ? '$pending report(s) waiting for review'
                  : 'All clear, no reports to review',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (needsReview)
            TextButton(onPressed: onOpenReports, child: Text('Review')),
        ],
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

  Widget _miniCard(String label, int value, Color color) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text('$value', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _hiddenTile(Post post) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.visibility_off_outlined, color: Colors.grey),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.title, style: TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  'Hidden after ${post.reportCount} report(s)',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}