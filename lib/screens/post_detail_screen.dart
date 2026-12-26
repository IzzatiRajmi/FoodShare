import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_helpers.dart';
import '../models/post_model.dart';
import '../services/report_service.dart';
import '../widgets/rating_badge.dart';
import 'edit_post_screen.dart';
import 'public_profile_screen.dart';

class PostDetailScreen extends StatelessWidget {
  final Post post;

  const PostDetailScreen({super.key, required this.post});

  bool get _isOwner =>
      FirebaseAuth.instance.currentUser?.uid == post.postedBy;

  Future<void> _reportPost(BuildContext context) async {
    final t = AppLocalizations.of(context)!;

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(t.reportTitle),
        children: ReportService.reasons
            .map(
              (r) => SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogContext, r),
                child: Text(t.reasonLabel(r)),
              ),
            )
            .toList(),
      ),
    );

    if (reason == null) return;

    final error = await ReportService().reportPost(post: post, reason: reason);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error == null ? t.reportThanks : t.serviceError(error)),
        ),
      );
      if (error == null) Navigator.pop(context);
    }
  }

  Future<void> _deletePost(BuildContext context) async {
    await FirebaseFirestore.instance.collection('posts').doc(post.id).delete();
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final status = post.effectiveStatus;

    Color statusColor;
    switch (status) {
      case 'Available':
        statusColor = Colors.green;
        break;
      case 'Limited':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.red;
    }

    final expiry = post.expiryTime.toDate();
    final expiryText =
        '${expiry.hour.toString().padLeft(2, '0')}:${expiry.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                _deletePost(context);
              } else if (value == 'edit') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditPostScreen(post: post),
                  ),
                );
              } else if (value == 'report') {
                _reportPost(context);
              }
            },
            itemBuilder: (context) => _isOwner
                ? [
                    PopupMenuItem(value: 'edit', child: Text(t.menuEdit)),
                    PopupMenuItem(value: 'delete', child: Text(t.menuDelete)),
                  ]
                : [
                    PopupMenuItem(value: 'report', child: Text(t.menuReport)),
                  ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            post.imageUrl.isNotEmpty
                ? Image.network(
                    post.imageUrl,
                    height: 240,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 240,
                      color: Colors.green[50],
                      child: Icon(Icons.fastfood,
                          size: 50, color: Colors.green[200]),
                    ),
                  )
                : Container(
                    height: 240,
                    color: Colors.green[50],
                    child: Icon(Icons.fastfood,
                        size: 50, color: Colors.green[200]),
                  ),
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          post.title,
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          t.statusLabel(status),
                          style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    t.categoryLabel(post.category),
                    style: TextStyle(
                      color: Colors.green[700],
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (post.category == 'Discount Food')
                    Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        t.priceBadge(post),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[800],
                        ),
                      ),
                    ),
                  SizedBox(height: 12),
                  FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('publicProfiles')
                        .doc(post.postedBy)
                        .get(),
                    builder: (context, snapshot) {
                      final data =
                          snapshot.data?.data() as Map<String, dynamic>?;
                      final username = (data?['username'] ?? '').toString();
                      final label = username.isNotEmpty
                          ? '@$username'
                          : (data?['name'] ?? t.unknownUser).toString();

                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PublicProfileScreen(userId: post.postedBy),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.green[100],
                                child: Icon(Icons.person,
                                    size: 20, color: Colors.green),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(label,
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    RatingBadge(userId: post.postedBy),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right, color: Colors.grey),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 18, color: Colors.grey),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(post.location,
                            style: TextStyle(fontSize: 15)),
                      ),
                    ],
                  ),
                  if (post.hasCoordinates) ...[
                    SizedBox(height: 12),
                    _LocationMap(post: post),
                  ],
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 18, color: Colors.grey),
                      SizedBox(width: 6),
                      Text(
                        t.expiresAt(expiryText),
                        style: TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationMap extends StatelessWidget {
  final Post post;

  const _LocationMap({required this.post});

  Future<void> _openInMaps() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${post.latitude},${post.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final point = LatLng(post.latitude!, post.longitude!);

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 160,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: point,
                initialZoom: 17,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.unifoodshare',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 40,
                      height: 40,
                      alignment: Alignment.topCenter,
                      child: Icon(Icons.location_on, color: Colors.red, size: 40),
                    ),
                  ],
                ),
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _openInMaps,
            icon: Icon(Icons.open_in_new),
            label: Text(t.openInMaps),
          ),
        ),
      ],
    );
  }
}
