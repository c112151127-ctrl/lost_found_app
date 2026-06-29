import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/item.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<LostItem>> getItems() {
    return _db
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => LostItem.fromFirestore(doc)).toList();
    });
  }

  Stream<List<LostItem>> getMyItems(String ownerId) {
    return _db
        .collection('items')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
      final items =
          snapshot.docs.map((doc) => LostItem.fromFirestore(doc)).toList();

      items.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });

      return items;
    });
  }

  Future<String> createItem({
    required String title,
    required String type,
    required String category,
    required String location,
    required String description,
    required String ownerId,
    required String ownerEmail,
  }) async {
    final docRef = await _db.collection('items').add({
      'title': title,
      'type': type,
      'category': category,
      'location': location,
      'description': description,
      'imageUrl': '',
      'ownerId': ownerId,
      'ownerEmail': ownerEmail,
      'status': '尋找中',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  Future<void> updateItem({
    required String itemId,
    required String title,
    required String type,
    required String category,
    required String location,
    required String description,
  }) async {
    await _db.collection('items').doc(itemId).update({
      'title': title,
      'type': type,
      'category': category,
      'location': location,
      'description': description,
    });
  }

  Future<void> updateImageUrl({
    required String itemId,
    required String imageUrl,
  }) async {
    await _db.collection('items').doc(itemId).update({
      'imageUrl': imageUrl,
    });
  }

  Future<void> updateStatus({
    required String itemId,
    required String status,
  }) async {
    await _db.collection('items').doc(itemId).update({
      'status': status,
    });
  }

  Future<void> deleteItem(String itemId) async {
    await _db.collection('items').doc(itemId).delete();
  }
}