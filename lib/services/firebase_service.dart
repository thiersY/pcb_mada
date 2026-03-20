import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category.dart';
import '../models/amplifier_schema.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirebaseService() {
    // Activer la persistence pour le cache hors ligne
    _firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  // ========== CATÉGORIES avec CACHE ==========
  
  Stream<List<Category>> getCategories() {
    return _firestore
        .collection('categories')
        .orderBy('name')
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          print('Catégories - Source: ${snapshot.metadata.isFromCache ? "CACHE" : "SERVEUR"}');
          
          return snapshot.docs
              .map((doc) => Category.fromFirestore(doc.data(), doc.id))
              .toList();
        });
  }

  Future<List<Category>> refreshCategories() async {
    final snapshot = await _firestore
        .collection('categories')
        .orderBy('name')
        .get(const GetOptions(source: Source.server));
    
    return snapshot.docs
        .map((doc) => Category.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  // ========== SCHÉMAS avec CACHE ==========
  
  Stream<List<AmplifierSchema>> getAllSchemas() {
    return _firestore
        .collection('schemas')
        .orderBy('uploadDate', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          print('Schémas - Source: ${snapshot.metadata.isFromCache ? "CACHE" : "SERVEUR"}');
          
          return snapshot.docs
              .map((doc) => AmplifierSchema.fromFirestore(doc))
              .toList();
        });
  }

  Stream<List<AmplifierSchema>> getSchemasByCategory(String categoryId) {
    return _firestore
        .collection('schemas')
        .where('categoryId', isEqualTo: categoryId)
        .orderBy('uploadDate', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          print('Schémas catégorie - Source: ${snapshot.metadata.isFromCache ? "CACHE" : "SERVEUR"}');
          
          return snapshot.docs
              .map((doc) => AmplifierSchema.fromFirestore(doc))
              .toList();
        });
  }

  Stream<List<AmplifierSchema>> getSchemasByType(String type) {
    return _firestore
        .collection('schemas')
        .where('type', isEqualTo: type)
        .orderBy('uploadDate', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => snapshot.docs
            .map((doc) => AmplifierSchema.fromFirestore(doc))
            .toList());
  }

  Future<List<AmplifierSchema>> refreshSchemas() async {
    final snapshot = await _firestore
        .collection('schemas')
        .orderBy('uploadDate', descending: true)
        .get(const GetOptions(source: Source.server));
    
    return snapshot.docs
        .map((doc) => AmplifierSchema.fromFirestore(doc))
        .toList();
  }

  Future<void> incrementDownloadCount(String schemaId) async {
    await _firestore.collection('schemas').doc(schemaId).update({
      'downloads': FieldValue.increment(1),
    });
  }

  Future<List<AmplifierSchema>> searchSchemas(String query) async {
    final snapshot = await _firestore
        .collection('schemas')
        .orderBy('title')
        .startAt([query])
        .endAt([query + '\uf8ff'])
        .get();
    
    return snapshot.docs
        .map((doc) => AmplifierSchema.fromFirestore(doc))
        .toList();
  }

  Stream<bool> isConnected() {
    return _firestore
        .collection('schemas')
        .limit(1)
        .snapshots()
        .map((snapshot) => !snapshot.metadata.isFromCache);
  }

  Future<Map<String, int>> getStats() async {
    final categoriesSnapshot = await _firestore.collection('categories').get();
    final schemasSnapshot = await _firestore.collection('schemas').get();
    
    return {
      'categories': categoriesSnapshot.size,
      'schemas': schemasSnapshot.size,
    };
  }
}