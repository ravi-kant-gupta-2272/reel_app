import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reel_model.dart';

import 'package:flutter/material.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Fetch reels from array inside reels/data document
  Future<List<ReelModel>> fetchReels({
    DocumentSnapshot? lastDocument,
    
    int limit = 10,
  }) async {
    try {
      final docSnapshot = await _db
          .collection('reels')
          .doc('data')
          .get();

      if (!docSnapshot.exists) {
        debugPrint('FirestoreService: reels/data document not found');
        return [];
      }

      final data = docSnapshot.data() as Map<String, dynamic>;
      final reelsArray = data['reels'] as List<dynamic>? ?? [];

      final allReels = reelsArray
          .map((item) => ReelModel.fromMap(item as Map<String, dynamic>))
          .toList();

      // Manual pagination using lastDocument's id
      if (lastDocument != null) {
        final lastData = lastDocument.data() as Map<String, dynamic>?;
        final lastId = lastData?['id'] as String?;
        if (lastId != null) {
          final lastIndex =
              allReels.indexWhere((r) => r.id == lastId);
          if (lastIndex != -1) {
            final start = lastIndex + 1;
            final end = (start + limit).clamp(0, allReels.length);
            return allReels.sublist(start, end);
          }
        }
      }

      // First page
      return allReels.take(limit).toList();
    } catch (e) {
      debugPrint('FirestoreService error: $e');
      return [];
    }
  }

  // Increment likes inside the array item
  Future<void> likesReel(String reelId) async {
    try {
      final docRef = _db.collection('reels').doc('data');
      final docSnapshot = await docRef.get();

      if (!docSnapshot.exists) return;

      final data = docSnapshot.data() as Map<String, dynamic>;
      final reelsArray = List<Map<String, dynamic>>.from(
        (data['reels'] as List<dynamic>).map(
          (item) => Map<String, dynamic>.from(item as Map),
        ),
      );

      final index = reelsArray.indexWhere((r) => r['id'] == reelId);
      if (index == -1) return;

      reelsArray[index]['likes'] =
          ((reelsArray[index]['likes'] ?? 0) as num).toInt() + 1;

      await docRef.update({'reels': reelsArray});
    } catch (e) {
      debugPrint('likesReel error: $e');
    }
  }
}
