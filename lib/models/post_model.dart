import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String id;
  final String title;
  final String category; // "Free Food" or "Discount Food"
  final String status; // "Available", "Limited", "Finished"
  final String location;
  final String imageUrl;
  final String postedBy;
  final Timestamp expiryTime;
  final Timestamp createdAt;
  final int reportCount;
  final double price;
  final bool isHidden;
  final double? latitude;
  final double? longitude;

  Post({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.location,
    required this.imageUrl,
    required this.postedBy,
    required this.expiryTime,
    required this.createdAt,
    required this.reportCount,
    required this.price,
    required this.isHidden,
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  //True if expiry time has already passed
  bool get isExpired => expiryTime.toDate().isBefore(DateTime.now());
  bool get isLongExpired =>
    expiryTime.toDate().add(Duration(hours: 3)).isBefore(DateTime.now());
  //True status the user should actually see
  String get effectiveStatus => isExpired ? 'Finished' : status ;
  String get priceLabel {
    if (category == 'Free Food') return 'Free';
    if (price >0 ) return 'RM ${price.toStringAsFixed(2)}';
    return 'Discount';
  }
  String get timeLeftLabel{
    if (isExpired) return 'Expired';
    final diff = expiryTime.toDate().difference(DateTime.now());
    if (diff.inHours >= 24) return 'Expires in ${diff.inDays}d';
    if (diff.inHours >= 1){
      return 'Expires in ${diff.inHours}h ${diff.inMinutes % 60}m';
    }
    return 'Expires in ${diff.inMinutes}m';
  }

  // Converts a Firestore document into a Post object
  factory Post.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Post(
      id: doc.id,
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      status: data['status'] ?? 'Available',
      location: data['location'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      postedBy: data['postedBy'] ?? '',
      expiryTime: data['expiryTime'] ?? Timestamp.now(),
      createdAt: data['createdAt'] ?? Timestamp.now(),
      reportCount: data['reportCount'] ?? 0,
      price: (data['price']??0).toDouble(), // mean if the doest exist use 0 
      isHidden: data['isHidden'] ?? false,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
    );
  }
}