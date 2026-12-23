import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_helpers.dart';
import '../models/post_model.dart';
import '../services/auth_service.dart';
import '../widgets/language_button.dart';
import '../widgets/post_card.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  String _searchQuery = '';
  String _userName = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(minutes: 1), (timer) {
      if (mounted) setState(() {});
    });
    _loadUserName();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUserName() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    final fullName = (doc.data()?['name'] ?? '').toString();

    if (mounted) {
      setState(() {
        _userName = fullName.split(' ').first;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          t.appName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          const LanguageButton(),
          IconButton(
            icon: Icon(Icons.person_outline, color: Colors.green[700]),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.green[700]),
            onPressed: () async {
              await _authService.logout();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _userName.isEmpty ? t.greeting : t.greetingNamed(_userName),
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 2),
                  Text(
                    t.homeSubtitle,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: t.searchHint,
                prefixIcon: Icon(Icons.search),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                _filterChip('All', t),
                SizedBox(width: 10),
                _filterChip('Free Food', t),
                SizedBox(width: 10),
                _filterChip('Discount Food', t),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(t.errUnknown));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                final allPosts = docs
                    .map((doc) => Post.fromFirestore(doc))
                    .where((p) => !p.isHidden)
                    .where((p) => !p.isLongExpired)
                    .toList();

                final filtered = _selectedFilter == 'All'
                    ? allPosts
                    : allPosts
                        .where((p) => p.category == _selectedFilter)
                        .toList();

                final searched = _searchQuery.isEmpty
                    ? filtered
                    : filtered
                        .where((p) =>
                            p.title.toLowerCase().contains(_searchQuery) ||
                            p.location.toLowerCase().contains(_searchQuery))
                        .toList();

                final active =
                    searched.where((p) => p.effectiveStatus != 'Finished');
                final finished =
                    searched.where((p) => p.effectiveStatus == 'Finished');
                final posts = [...active, ...finished];

                if (posts.isEmpty) {
                  String message = '';
                  if (_searchQuery.isNotEmpty) {
                    message = t.noResultsFor(_searchQuery);
                  } else if (_selectedFilter == 'All') {
                    message = t.noFoodYet;
                  } else {
                    message = t.noCategoryNow(
                      t.categoryLabel(_selectedFilter).toLowerCase(),
                    );
                  }
                  return Center(
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  );
                }

                return (_selectedFilter == 'All' && _searchQuery.isEmpty)
                    ? _buildSections(posts, t)
                    : _buildList(posts);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String value, AppLocalizations t) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey[300]!,
          ),
        ),
        child: Text(
          t.categoryLabel(value),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildList(List<Post> posts) {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        return PostCard(post: posts[index]);
      },
    );
  }

  Widget _buildSections(List<Post> posts, AppLocalizations t) {
    final free = posts.where((p) => p.category == 'Free Food').toList();
    final discount =
        posts.where((p) => p.category == 'Discount Food').toList();

    return ListView(
      padding: EdgeInsets.symmetric(vertical: 8),
      children: [
        _buildSection('Free Food', free, t),
        _buildSection('Discount Food', discount, t),
      ],
    );
  }

  Widget _buildSection(String category, List<Post> posts, AppLocalizations t) {
    final label = t.categoryLabel(category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedFilter = category),
                child: Text(
                  t.seeAll,
                  style: TextStyle(
                    color: Colors.green[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (posts.isEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              t.noCategorySection(label.toLowerCase()),
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          SizedBox(
            height: 270,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: posts.length > 10 ? 10 : posts.length,
              separatorBuilder: (context, index) => SizedBox(width: 12),
              itemBuilder: (context, index) {
                return PostCard(post: posts[index], width: 240);
              },
            ),
          ),
      ],
    );
  }
}