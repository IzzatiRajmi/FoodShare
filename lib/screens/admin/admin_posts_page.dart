import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/post_model.dart';
// The read-only detail screen we write next (same folder, so no '../').
import 'admin_post_detail_screen.dart';

// A StatefulWidget is TWO classes. This first one is the "widget" itself.
// It's stateful because the page remembers things that change (search text, chosen chip).
class AdminPostsPage extends StatefulWidget {
  // Constructor: the recipe to create this page. 'const' = it never changes.
  // 'super.key' passes an optional key to the parent class.
  const AdminPostsPage({super.key});

  // @override = "I'm replacing a method the parent already has".
  // createState() is required by StatefulWidget. It creates the second class (the State).
  @override
  State<AdminPostsPage> createState() => _AdminPostsPageState();
}

// The second class holds the memory and builds the screen.
// '_' = private to this file. 'State<AdminPostsPage>' links it to the widget above.
class _AdminPostsPageState extends State<AdminPostsPage> {
  // A controller connected to the search box, so we can read and clear its text.
  // final = assigned once. TextEditingController = Flutter class. _searchController = your name.
  final TextEditingController _searchController = TextEditingController();
  // Holds the current search text. Empty text = no search. This CHANGES, so no 'final'.
  String _searchQuery = '';
  // Holds the selected chip name. Starts on 'All'. Also changes, so no 'final'.
  String _filter = 'All';

  // The chip names, in one list. 'static const' = belongs to the class, never changes.
  // List<String> = a list where every item is text.
  static const List<String> _filters = [
    'All', // every post
    'Reported', // posts with at least 1 report
    'Hidden', // posts hidden after 3 reports
    'Active', // visible and not finished
    'Finished', // expired or marked finished
    'Free Food', // category
    'Discount Food', // category
  ];

  // @override: State has a dispose() method that runs when the page closes.
  @override
  void dispose() {
    // Release the controller's memory, like you did in your login screen.
    _searchController.dispose();
    // Then let the parent do its own cleanup.
    super.dispose();
  }

  // Returns true if post 'p' should be shown under the current chip.
  // bool = true/false. (Post p) = it receives one post named p.
  bool _matchesFilter(Post p) {
    // switch checks _filter against each 'case' and runs the matching one.
    switch (_filter) {
      case 'Reported':
        return p.reportCount > 0; // true if it has any reports
      case 'Hidden':
        return p.isHidden; // true if hidden (the field you added in Stage 1)
      case 'Active':
        // && means "and": visible AND not finished. ! means "not".
        return !p.isHidden && p.effectiveStatus != 'Finished';
      case 'Finished':
        return p.effectiveStatus == 'Finished'; // uses the expiry-aware status
      case 'Free Food':
        return p.category == 'Free Food'; // == compares two values
      case 'Discount Food':
        return p.category == 'Discount Food';
      default:
        return true; // 'All': every post passes
    }
  }

  // Picks a color for a status. Color = Flutter class.
  Color _statusColor(String status) {
    switch (status) {
      case 'Available':
        return Colors.green;
      case 'Limited':
        return Colors.orange;
      default:
        return Colors.red; // anything else, i.e. Finished
    }
  }

  // build() is the method Flutter calls to draw the page.
  @override
  Widget build(BuildContext context) {
    // Column stacks its children vertically: search box, chips, list.
    return Column(
      children: [
        // ── 1) THE SEARCH BOX ──
        // Padding adds empty space around its child. fromLTRB = Left, Top, Right, Bottom.
        Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController, // connects the box to our controller
            // onChanged runs on EVERY keystroke. 'value' is the text typed so far.
            onChanged: (value) {
              // setState tells Flutter: "something changed, redraw the screen".
              setState(() {
                // trim() removes spaces at the ends; toLowerCase() makes 'Burger' match 'burger'.
                _searchQuery = value.trim().toLowerCase();
              });
            },
            // decoration controls how the box looks.
            decoration: InputDecoration(
              hintText: 'Search by title or location', // grey placeholder text
              prefixIcon: Icon(Icons.search), // magnifier on the left
              // suffixIcon = icon on the right. '? :' is shorthand if/else:
              // if the search is empty -> nothing (null), otherwise -> an X button.
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear(); // empties the text box
                        setState(() {
                          _searchQuery = ''; // reset our variable too
                        });
                      },
                    ),
              filled: true, // allow a background color
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(vertical: 0), // keeps the box slim
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14), // rounded corners
                borderSide: BorderSide.none, // hide the outline
              ),
            ),
          ),
        ),

        // ── 2) THE FILTER CHIPS (scroll sideways) ──
        // A sideways list MUST be given a fixed height, so we wrap it in a SizedBox.
        SizedBox(
          height: 44,
          // ListView.separated = a list with a gap built between items.
          child: ListView.separated(
            scrollDirection: Axis.horizontal, // this one line makes it scroll sideways
            padding: EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filters.length, // how many chips: 7
            // Builds the gap between two chips: an invisible 8px-wide box.
            separatorBuilder: (context, index) => SizedBox(width: 8),
            // Builds ONE chip. Flutter calls this once per index (0 to 6).
            itemBuilder: (context, index) {
              final f = _filters[index]; // the chip name at this position
              final selected = _filter == f; // true if this chip is the chosen one
              // ChoiceChip = Flutter's ready-made selectable chip.
              return ChoiceChip(
                label: Text(f), // the text on the chip
                selected: selected, // highlighted or not
                showCheckmark: false, // hide the tick mark
                selectedColor: Colors.green, // background when selected
                backgroundColor: Colors.white, // background when not selected
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.black87, // text color flips
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                // Runs when tapped. '_' means "I don't need the value Flutter gives me".
                // => is shorthand for a function with one statement.
                onSelected: (_) => setState(() => _filter = f),
              );
            },
          ),
        ),

        // ── 3) THE LIST OF POSTS ──
        // Expanded = "take all the remaining height". Required for a list inside a Column.
        Expanded(
          // StreamBuilder listens to Firestore LIVE and redraws when data changes.
          child: StreamBuilder<QuerySnapshot>(
            // The stream = the live data source: all posts, newest first.
            stream: FirebaseFirestore.instance
                .collection('posts') // the 'posts' collection
                .orderBy('createdAt', descending: true) // newest first
                .snapshots(), // .snapshots() = live updates (.get() would be one time)
            // builder runs every time new data arrives. 'snapshot' holds the data/status.
            builder: (context, snapshot) {
              // If Firestore returned an error (for example a permission problem).
              if (snapshot.hasError) {
                return Center(child: Text('Could not load posts.'));
              }
              // hasData is false until the first answer arrives -> show a spinner.
              if (!snapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(color: Colors.green),
                );
              }

              // 'snapshot.data!' = the data (the ! says "I checked it exists").
              // '.docs' = the list of documents. '.map(...)' converts each document
              // into a Post object using your fromFirestore. '.toList()' makes it a list.
              final all = snapshot.data!.docs
                  .map((d) => Post.fromFirestore(d))
                  .toList();

              // Apply TWO filters one after the other.
              final posts = all
                  .where(_matchesFilter) // filter 1: the chip (we pass the function itself)
                  .where((p) =>
                      _searchQuery.isEmpty || // no search typed -> keep everything
                      p.title.toLowerCase().contains(_searchQuery) || // OR title contains it
                      p.location.toLowerCase().contains(_searchQuery)) // OR location does
                  .toList();

              // Sort in place. The function gets two posts, a and b, and returns a number:
              // negative = a first, positive = b first, 0 = equal.
              posts.sort((a, b) {
                // Writing b first means BIGGER report counts come first.
                final byReports = b.reportCount.compareTo(a.reportCount);
                // If the counts differ, that decides the order.
                if (byReports != 0) return byReports;
                // If equal, newest first.
                return b.createdAt.compareTo(a.createdAt);
              });

              // Nothing matched the filter/search -> friendly message.
              if (posts.isEmpty) {
                return Center(
                  child: Text(
                    'No posts match this filter.',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              // A second Column: a small count line on top, the list below it.
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Align(
                      alignment: Alignment.centerLeft, // push the text to the left
                      child: Text(
                        // ${...} puts a value inside text.
                        'Showing ${posts.length} of ${all.length} posts',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ),
                  ),
                  Expanded(
                    // ListView.builder builds only the rows currently on screen (efficient).
                    child: ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: posts.length, // number of rows
                      // For each row index, build a tile from that post.
                      itemBuilder: (context, index) => _postTile(posts[index]),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  // Draws ONE post row. Receives a Post named p.
  Widget _postTile(Post p) {
    // Expiry-aware status: shows 'Finished' if the time has passed.
    final status = p.effectiveStatus;
    // Shorthand if/else: Free Food just says 'Free Food', Discount adds the price.
    final categoryText = p.category == 'Free Food'
        ? 'Free Food'
        : '${p.category} • ${p.priceLabel}';

    // GestureDetector makes anything inside it tappable.
    return GestureDetector(
      onTap: () {
        // Navigator.push opens a new screen on top of this one.
        Navigator.push(
          context,
          // MaterialPageRoute describes the screen to open (the standard slide animation).
          MaterialPageRoute(
            // Create the detail screen and hand it the tapped post.
            builder: (context) => AdminPostDetailScreen(post: p),
          ),
        );
      },
      // The white rounded card.
      child: Container(
        margin: EdgeInsets.only(bottom: 10), // gap below each card
        padding: EdgeInsets.all(10), // space inside the card
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        // Row places children side by side: photo | text | arrow.
        child: Row(
          children: [
            // ClipRRect cuts its child into a rounded rectangle (rounds the photo's corners).
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              // If the post has a photo URL (from Cloudinary), load it; otherwise a placeholder.
              child: p.imageUrl.isNotEmpty
                  ? Image.network(
                      p.imageUrl,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover, // fill the box, cropping the extra
                      // If the picture fails to load, show the placeholder instead.
                      errorBuilder: (context, error, stackTrace) =>
                          _thumbPlaceholder(),
                    )
                  : _thumbPlaceholder(),
            ),
            SizedBox(width: 12), // horizontal gap between photo and text
            // Expanded makes the text column take all the leftover width.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // align text to the left
                children: [
                  Text(
                    p.title,
                    maxLines: 1, // never wrap to a second line
                    overflow: TextOverflow.ellipsis, // too long -> cut with "..."
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  SizedBox(height: 2), // tiny vertical gap
                  Text(
                    categoryText,
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                  Text(
                    p.timeLeftLabel, // e.g. "Expires in 1h 20m" (your getter in Post)
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                  SizedBox(height: 6),
                  // Wrap = like a Row, but drops to a new line when there's no room.
                  Wrap(
                    spacing: 6, // horizontal gap between tags
                    runSpacing: 4, // vertical gap if it wraps
                    children: [
                      _tag(status, _statusColor(status)), // always show the status tag
                      // 'if' inside a list: only add this tag when the condition is true.
                      if (p.isHidden) _tag('Hidden', Colors.blueGrey),
                      if (p.reportCount > 0)
                        _tag('${p.reportCount} report(s)', Colors.red),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey), // the ">" arrow
          ],
        ),
      ),
    );
  }

  // Draws one small colored pill, like "Finished" or "2 report(s)".
  // Written once and called many times, so the style stays consistent.
  Widget _tag(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        // withValues(alpha: 0.12) = the same color but 12% visible (a pale background).
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color, // the text uses the full-strength color
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // The grey-green box with a food icon, shown when a post has no photo.
  Widget _thumbPlaceholder() {
    return Container(
      width: 72,
      height: 72,
      color: Colors.green[50],
      child: Icon(Icons.fastfood, color: Colors.green[200]),
    );
  }
}