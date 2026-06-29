import 'package:cloud_firestore/cloud_firestore.dart';

class LostItem {
  final String id;
  final String title;
  final String type;
  final String category;
  final String location;
  final String description;
  final String imageUrl;
  final String ownerId;
  final String ownerEmail;
  final String status;
  final Timestamp? createdAt;

  LostItem({
    required this.id,
    required this.title,
    required this.type,
    required this.category,
    required this.location,
    required this.description,
    required this.imageUrl,
    required this.ownerId,
    required this.ownerEmail,
    required this.status,
    required this.createdAt,
  });

  factory LostItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return LostItem(
      id: doc.id,
      title: data['title'] ?? '',
      type: data['type'] ?? '',
      category: data['category'] ?? '',
      location: data['location'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      ownerId: data['ownerId'] ?? '',
      ownerEmail: data['ownerEmail'] ?? '',
      status: data['status'] ?? '尋找中',
      createdAt: data['createdAt'],
    );
  }

  DateTime? get createdDate => createdAt?.toDate();
}