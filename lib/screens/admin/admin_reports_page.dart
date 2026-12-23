import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/post_model.dart';
import '../../services/admin_service.dart';
import 'admin_post_detail_screen.dart';

class AdminReportsPage extends StatefulWidget{
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  bool _showHistory = false;
  final AdminService _admin = AdminService();

  String _formatDate(Timestamp ts){
    final d= ts.toDate(); //timestamp-> normal dart DateTime
    final hh = d.hour.toString().padLeft(2, '0'); //5 -> "05"
    final mm = d.minute.toString().padLeft(2, '0'); 
    return '${d.day}/${d.month}/{d.year} $hh:$mm';
  }
  int _millis(dynamic ts) => ts is Timestamp ? ts.millisecondsSinceEpoch : 0;

  Future<bool> _confirm({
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
            onPressed: () => Navigator.pop(dialogContext,false),
            child: Text('cancel'),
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
    return result ?? false; //if tekan kt luar kotak dia jadi null kira no
  }

   Future<void> _dismiss(String postId) async {
    final ok = await _confirm(
      title: 'Dismiss these reports?',
      message: 'The post will be visible to users again and its report '
          'count will be reset.',
      confirmLabel: 'Dismiss',
      color: Colors.green,
    );
    if (!ok) return; // admin pressed Cancel

    // restorePost sets isHidden=false, reportCount=0 and closes the reports
    final error = await _admin.restorePost(postId);
    // After an 'await', check the screen still exists before using 'context'
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Reports dismissed. The post is visible again.')),
    );
  }

  // REMOVE: delete the post for everyone (the reports stay as a record)
  Future<void> _remove(String postId) async {
    final ok = await _confirm(
      title: 'Remove this post?',
      message: 'The post will be deleted for everyone. This cannot be '
          'undone. The reports are kept as a record.',
      confirmLabel: 'Remove',
      color: Colors.red,
    );
    if (!ok) return;

    final error = await _admin.removePost(postId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Post removed.')),
    );
  }

  // CLEAR: the post is already gone, so just close its reports
  Future<void> _clearOrphan(String postId) async {
    final error = await _admin.closeReports(postId, 'removed');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Reports cleared.')),
    );
  }

  // Colors for the status words shown in the History tab
  Color _reportStatusColor(String status) {
    switch (status) {
      case 'removed':
        return Colors.red;
      case 'dismissed':
        return Colors.blueGrey;
      default:
        return Colors.orange; // 'pending'
    }
  }

  @override
  Widget build(BuildContext context) {
    // Column stacks the tab chips on top and the list below
    return Column(
      children: [
        // ── The two tab chips ──
        Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              ChoiceChip(
                label: Text('Pending'),
                selected: !_showHistory, // selected when we are NOT on history
                showCheckmark: false,
                selectedColor: Colors.green,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: !_showHistory ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                // Tapping sets the tab and redraws the page
                onSelected: (_) => setState(() => _showHistory = false),
              ),
              SizedBox(width: 8), // gap between the two chips
              ChoiceChip(
                label: Text('History'),
                selected: _showHistory,
                showCheckmark: false,
                selectedColor: Colors.green,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: _showHistory ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _showHistory = true),
              ),
            ],
          ),
        ),
        // ── The list, filled by one live stream of ALL reports ──
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            // No filter or sort here, so no Firestore index is needed.
            // We filter and sort inside the app instead.
            stream: FirebaseFirestore.instance.collection('reports').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Could not load reports.'));
              }
              if (!snapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(color: Colors.green),
                );
              }

              // Turn every document into a plain Map (field name -> value)
              final all = snapshot.data!.docs
                  .map((d) => d.data() as Map<String, dynamic>)
                  .toList();

              // Pick which view to build, using the shorthand if/else
              return _showHistory ? _buildHistory(all) : _buildPending(all);
            },
          ),
        ),
      ],
    );
  }

  // ── PENDING TAB ──
  Widget _buildPending(List<Map<String, dynamic>> all) {
    // Keep only the reports that are still waiting for review
    final pending = all.where((r) => r['status'] == 'pending').toList();

    // Nothing to review -> friendly message
    if (pending.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min, // the column is only as tall as its content
          children: [
            Icon(Icons.check_circle_outline, size: 48, color: Colors.green[300]),
            SizedBox(height: 8),
            Text('No reports to review', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    // GROUP the reports by post.
    // A Map is a dictionary: key = postId, value = the list of reports for that post.
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final r in pending) {
      final postId = (r['postId'] ?? '').toString();
      // putIfAbsent creates an empty list the first time we see this postId,
      // then .add(r) puts the report into that post's list
      groups.putIfAbsent(postId, () => []).add(r);
    }

    // Turn the map into a list of (postId, reports) pairs so we can sort it
    final entries = groups.entries.toList();
    // Most reports first. Writing b before a means "bigger first".
    entries.sort((a, b) => b.value.length.compareTo(a.value.length));

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: entries.length, // one card per reported post
      itemBuilder: (context, index) =>
          _groupCard(entries[index].key, entries[index].value),
    );
  }

  // One card = one reported post with all of its pending reports
  Widget _groupCard(String postId, List<Map<String, dynamic>> reports) {
    // Newest report first
    reports.sort((a, b) => _millis(b['createdAt']).compareTo(_millis(a['createdAt'])));

    // We copied the title and photo into each report when it was created,
    // so we can still show them even if the post has been deleted
    final first = reports.first;
    final title = (first['postTitle'] ?? 'Untitled').toString();
    final imageUrl = (first['postImageUrl'] ?? '').toString();

    // A SECOND live stream: this one watches just this ONE post document,
    // so the card knows if the post is hidden, visible or deleted
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('posts').doc(postId).snapshots(),
      builder: (context, snap) {
        // Still loading the post -> small spinner so we don't flash "deleted"
        if (!snap.hasData) {
          return SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator(color: Colors.green)),
          );
        }

        // Does the post still exist in Firestore?
        final exists = snap.data!.exists;
        // If it exists, build a Post object. 'Post?' means "a Post or null".
        final Post? post = exists ? Post.fromFirestore(snap.data!) : null;

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top part: photo, title, tags. Tapping opens the detail screen ──
              InkWell(
                onTap: () {
                  if (post == null) return; // deleted post: nothing to open
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminPostDetailScreen(post: post),
                    ),
                  );
                },
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: imageUrl.isNotEmpty
                          ? Image.network(
                              imageUrl,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _thumbPlaceholder(),
                            )
                          : _thumbPlaceholder(),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _tag('${reports.length} report(s)', Colors.red),
                              // Show "Hidden" only if the post exists AND is hidden
                              if (post != null && post.isHidden)
                                _tag('Hidden', Colors.blueGrey),
                              // Show "Post deleted" if it no longer exists
                              if (!exists) _tag('Post deleted', Colors.grey),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // The ">" arrow only makes sense when the post can be opened
                    if (exists) Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
              Divider(height: 20), // a thin line between the sections
              // ── Middle part: one row per report ──
              // '...' spreads the list of rows into the Column's children
              ...reports.map((r) => _reasonRow(r)),
              SizedBox(height: 8),
              // ── Bottom part: the buttons ──
              if (exists)
                Row(
                  children: [
                    // Expanded makes each button take half of the width
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _dismiss(postId),
                        child: Text('Dismiss'),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        onPressed: () => _remove(postId),
                        child: Text('Remove post', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                )
              else
                // Post already deleted: one full-width button to close the reports
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _clearOrphan(postId),
                    child: Text('Clear reports'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // One line inside a card: a flag icon, the reason, and the time
  Widget _reasonRow(Map<String, dynamic> r) {
    // 'as Timestamp?' = "this is a Timestamp, or null". A brand-new report
    // can briefly have no time yet, because the server fills it in.
    final ts = r['createdAt'] as Timestamp?;
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(Icons.flag_outlined, size: 16, color: Colors.red[400]),
          SizedBox(width: 8),
          Expanded(
            child: Text((r['reason'] ?? 'No reason').toString()),
          ),
          // Show the time only if it exists
          if (ts != null)
            Text(
              _formatDate(ts),
              style: TextStyle(fontSize: 11, color: Colors.grey[700]),
            ),
        ],
      ),
    );
  }

  // ── HISTORY TAB ──
  Widget _buildHistory(List<Map<String, dynamic>> all) {
    // Keep reports that are NOT pending, i.e. already reviewed
    final history = all.where((r) => r['status'] != 'pending').toList();
    // Most recently reviewed first
    history.sort((a, b) => _millis(b['reviewedAt']).compareTo(_millis(a['reviewedAt'])));

    if (history.isEmpty) {
      return Center(
        child: Text('No reviewed reports yet', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final r = history[index]; // the report at this row
        final status = (r['status'] ?? '').toString();
        final reviewed = r['reviewedAt'] as Timestamp?;
        return Container(
          margin: EdgeInsets.only(bottom: 8),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (r['postTitle'] ?? 'Untitled').toString(),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      (r['reason'] ?? 'No reason').toString(),
                      style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                    ),
                    if (reviewed != null)
                      Text(
                        'Reviewed ${_formatDate(reviewed)}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                  ],
                ),
              ),
              _tag(status, _reportStatusColor(status)),
            ],
          ),
        );
      },
    );
  }

  // A small colored pill, like in the All Posts page
  Widget _tag(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12), // pale background
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  // The grey-green box shown when a photo is missing
  Widget _thumbPlaceholder() {
    return Container(
      width: 56,
      height: 56,
      color: Colors.green[50],
      child: Icon(Icons.fastfood, color: Colors.green[200]),
    );
  }
}