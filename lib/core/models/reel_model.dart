import 'package:cloud_firestore/cloud_firestore.dart';

class ReelModel {
  final String id;
  final String videoUrl;
  final String username;
  final String caption;
  final int likes;

  ReelModel({
    required this.id,
    required this.videoUrl,
    required this.username,
    required this.caption,
    required this.likes,
  });

  // ← from Firestore array map
  factory ReelModel.fromMap(Map<String, dynamic> data) {
    return ReelModel(
      id: data['id'] ?? '',
      videoUrl: data['videoUrl'] ?? '',
      username: data['username'] ?? '@unknown',
      caption: data['caption'] ?? '',
      likes: (data['likes'] ?? 0) is int
          ? data['likes']
          : (data['likes'] as num).toInt()
    );
  }

  factory ReelModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReelModel.fromMap({...data, 'id': doc.id});
  }

  ReelModel copyWith({int? likes}) {
    return ReelModel(
      id: id,
      videoUrl: videoUrl,
      username: username,
      caption: caption,
      likes: likes ?? this.likes
    );
  }
}