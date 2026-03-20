import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message.dart';
import '../models/user_profile.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== MESSAGES AVEC PAGINATION ==========

  // Écouter les messages récents (derniers 50)
  Stream<List<ChatMessage>> getRecentMessages({int limit = 50}) {
    return _firestore
        .collection('chat_messages')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatMessage.fromFirestore(doc))
              .toList()
              .reversed
              .toList();
        });
  }

  // Charger les anciens messages (pagination)
  Future<List<ChatMessage>> loadOlderMessages({
    required DateTime beforeDate,
    int limit = 50,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('chat_messages')
          .orderBy('timestamp', descending: true)
          .where('timestamp', isLessThan: Timestamp.fromDate(beforeDate))
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ChatMessage.fromFirestore(doc))
          .toList()
          .reversed
          .toList();
    } catch (e) {
      print('Erreur chargement anciens messages: $e');
      return [];
    }
  }

  // Vérifier s'il y a plus de messages à charger
  Future<bool> hasMoreMessages(DateTime beforeDate) async {
    try {
      final snapshot = await _firestore
          .collection('chat_messages')
          .orderBy('timestamp', descending: true)
          .where('timestamp', isLessThan: Timestamp.fromDate(beforeDate))
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Envoyer un message
  Future<void> sendMessage({
    required String userId,
    required String userName,
    required String userAvatar,
    required String message,
    String? imageUrl,
    String? replyToId,
  }) async {
    await _firestore.collection('chat_messages').add({
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'message': message,
      'timestamp': Timestamp.now(),
      'imageUrl': imageUrl,
      'replyToId': replyToId,
    });

    // Mettre à jour lastSeen de l'utilisateur
    await updateUserActivity(userId, userName, userAvatar);
  }

  // Supprimer un message (seulement son propre message)
  Future<void> deleteMessage(String messageId, String userId) async {
    final doc = await _firestore.collection('chat_messages').doc(messageId).get();
    final data = doc.data();
    
    if (data != null && data['userId'] == userId) {
      await _firestore.collection('chat_messages').doc(messageId).delete();
    }
  }

  // ========== UTILISATEURS ==========

  // Mettre à jour l'activité de l'utilisateur
  Future<void> updateUserActivity(String userId, String userName, String userAvatar) async {
    await _firestore.collection('users').doc(userId).set({
      'name': userName,
      'avatar': userAvatar,
      'lastSeen': Timestamp.now(),
      'isOnline': true,
    }, SetOptions(merge: true));
  }

  // Marquer comme hors ligne
  Future<void> setUserOffline(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'isOnline': false,
      'lastSeen': Timestamp.now(),
    });
  }

  // Obtenir les utilisateurs en ligne
  Stream<List<UserProfile>> getOnlineUsers() {
    return _firestore
        .collection('users')
        .where('isOnline', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => UserProfile.fromFirestore(doc)).toList());
  }

  // Compter les messages non lus (fonctionnalité future)
  Future<int> getUnreadCount(String userId, DateTime lastReadTime) async {
    final snapshot = await _firestore
        .collection('chat_messages')
        .where('timestamp', isGreaterThan: Timestamp.fromDate(lastReadTime))
        .where('userId', isNotEqualTo: userId)
        .get();
    
    return snapshot.size;
  }

  // Obtenir un message spécifique (pour les réponses)
  Future<ChatMessage?> getMessage(String messageId) async {
    try {
      final doc = await _firestore.collection('chat_messages').doc(messageId).get();
      if (doc.exists) {
        return ChatMessage.fromFirestore(doc);
      }
    } catch (e) {
      print('Erreur récupération message: $e');
    }
    return null;
  }
}