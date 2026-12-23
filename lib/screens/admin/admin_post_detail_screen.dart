import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/post_model.dart';
import '../../services/admin_service.dart';

class AdminPostDetailScreen extends StatelessWidget {
  final Post post;

  const AdminPostDetailScreen({super.key, required this.post});

  String _formatDate(Timestamp ts) {
    final d = ts.toDate();
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}  $hh:$mm';
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required Color color,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              confirmLabel,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _remove(BuildContext context) async {
    final ok = await _confirm(
      context,
      title: 'Remove this post?',
      message:
          'The post will be deleted for everyone. This cannot be undone. '
          'Its reports are kept as a record.',
      confirmLabel: 'Remove',
      color: Colors.red,
    );
    if (!ok) return;

    final error = await AdminService().removePost(post.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Post removed.')),
    );
    if (error == null) Navigator.pop(context);
  }

  Future<void> _restore(BuildContext context) async {
    final ok = await _confirm(
      context,
      title: 'Restore this post?',
      message:
          'The post will be visible to users again and its report count '
          'will be reset. Pending reports will be marked as dismissed.',
      confirmLabel: 'Restore',
      color: Colors.green,
    );
    if (!ok) return;

    final error = await AdminService().restorePost(post.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Post restored.')),
    );
    if (error == null) Navigator.pop(context);
  }

  Color _reportStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'removed':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = post.effectiveStatus;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Post details'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            post.imageUrl.isNotEmpty
                ? Image.network(
                    post.imageUrl,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _imagePlaceholder(),
                  )
                : _imagePlaceholder(),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (post.isHidden)
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.visibility_off, color: Colors.blueGrey),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'This post is hidden from users after '
                              '${post.reportCount} report(s).',
                            ),
                          ),
                        ],
                      ),
                    ),
                  Text(
                    post.title,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    post.category == 'Free Food'
                        ? 'Free Food'
                        : '${post.category} • ${post.priceLabel}',
                    style: TextStyle(
                      color: Colors.green[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 16),
                  _infoRow(Icons.info_outline, 'Status', status),
                  _infoRow(Icons.location_on_outlined, 'Location', post.location),
                  _infoRow(Icons.access_time, 'Time left', post.timeLeftLabel),
                  _infoRow(Icons.event, 'Posted on', _formatDate(post.createdAt)),
                  FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('users')
                        .doc(post.postedBy)
                        .get(),
                    builder: (context, snapshot) {
                      final data = snapshot.data?.data() as Map<String, dynamic>?;
                      final name =
                          snapshot.connectionState == ConnectionState.done
                              ? (data?['name'] ?? 'Unknown user')
                              : 'Loading...';
                      return _infoRow(Icons.person_outline, 'Posted by', '$name');
                    },
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Reports on this post',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('reports')
                        .where('postId', isEqualTo: post.id)
                        .snapshots(),
                    builder: (context, snapshot) {
                      final docs = snapshot.data?.docs ?? [];
                      if (docs.isEmpty) {
                        return Text(
                          'No reports on this post.',
                          style: TextStyle(color: Colors.grey),
                        );
                      }
                      return Column(
                        children: docs.map((d) {
                          final r = d.data() as Map<String, dynamic>;
                          final reportStatus = (r['status'] ?? 'pending').toString();
                          final ts = r['createdAt'] as Timestamp?;
                          return Container(
                            width: double.infinity,
                            margin: EdgeInsets.only(bottom: 8),
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.flag_outlined, color: Colors.red[400]),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (r['reason'] ?? 'No reason').toString(),
                                        style: TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      if (ts != null)
                                        Text(
                                          _formatDate(ts),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Text(
                                  reportStatus,
                                  style: TextStyle(
                                    color: _reportStatusColor(reportStatus),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  SizedBox(height: 20),
                  if (post.isHidden)
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(Icons.visibility, color: Colors.white),
                        label: Text(
                          'Restore post',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        onPressed: () => _restore(context),
                      ),
                    ),
                  if (post.isHidden) SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(Icons.delete_outline, color: Colors.red),
                      label: Text(
                        'Remove post',
                        style: TextStyle(color: Colors.red, fontSize: 16),
                      ),
                      onPressed: () => _remove(context),
                    ),
                  ),
                  SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[700]),
          SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(label, style: TextStyle(color: Colors.grey[700])),
          ),
          Expanded(
            child: Text(value, style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 220,
      width: double.infinity,
      color: Colors.green[50],
      child: Icon(Icons.fastfood, size: 50, color: Colors.green[200]),
    );
  }
}