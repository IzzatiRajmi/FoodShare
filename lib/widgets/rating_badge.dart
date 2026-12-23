import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../l10n/app_localizations.dart';

class RatingBadge extends StatelessWidget {
  final String userId;

  const RatingBadge({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('ratings')
          .where('posterId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return Text(
            t.noRatingsYet,
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          );
        }

        double total = 0;
        for (final d in docs) {
          final data = d.data() as Map<String, dynamic>;
          total += ((data['stars'] ?? 0) as num).toDouble();
        }
        final average = total / docs.length;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, size: 16, color: Colors.amber[700]),
            SizedBox(width: 4),
            Text(
              '${average.toStringAsFixed(1)} (${docs.length})',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        );
      },
    );
  }
}