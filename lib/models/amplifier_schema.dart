import 'package:cloud_firestore/cloud_firestore.dart';

class AmplifierSchema {
  final String id;
  final String title;
  final String categoryId;
  final String imageUrl;
  final String thumbnailUrl;
  final String description;
  final String shortDescription; // Nouveau
  final String? pdfUrl; // Nouveau - URL du PDF
  final DateTime uploadDate;
  final List<String> tags;
  final int downloads;
  final String type;

  AmplifierSchema({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.imageUrl,
    required this.thumbnailUrl,
    required this.description,
    this.shortDescription = '',
    this.pdfUrl,
    required this.uploadDate,
    required this.tags,
    this.downloads = 0,
    this.type = 'schema',
  });

  factory AmplifierSchema.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AmplifierSchema(
      id: doc.id,
      title: data['title'] ?? '',
      categoryId: data['categoryId'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      thumbnailUrl: data['thumbnailUrl'] ?? '',
      description: data['description'] ?? '',
      shortDescription: data['shortDescription'] ?? '',
      pdfUrl: data['pdfUrl'],
      uploadDate: (data['uploadDate'] as Timestamp).toDate(),
      tags: List<String>.from(data['tags'] ?? []),
      downloads: data['downloads'] ?? 0,
      type: data['type'] ?? 'schema',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'categoryId': categoryId,
      'imageUrl': imageUrl,
      'thumbnailUrl': thumbnailUrl,
      'description': description,
      'shortDescription': shortDescription,
      'pdfUrl': pdfUrl,
      'uploadDate': Timestamp.fromDate(uploadDate),
      'tags': tags,
      'downloads': downloads,
      'type': type,
    };
  }
}