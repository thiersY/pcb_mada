import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class UserService {
  static const String _keyUserId = 'user_id';
  static const String _keyUserName = 'user_name';
  static const String _keyUserAvatar = 'user_avatar';

  // Liste d'avatars (emojis)
  static const List<String> avatars = [
    '👨‍🔧', '👩‍🔧', '🧑‍💻', '👨‍💻', '👩‍💻',
    '🦸‍♂️', '🦸‍♀️', '🧙‍♂️', '🧙‍♀️', '🧑‍🎓',
    '👨‍🎓', '👩‍🎓', '🧑‍🔬', '👨‍🔬', '👩‍🔬',
    '🤖', '👽', '🦊', '🐼', '🐯'
  ];

  // Générer un ID unique
  String _generateUserId() {
    return 'user_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
  }

  // Obtenir ou créer le profil utilisateur
  Future<Map<String, String>> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    
    String? userId = prefs.getString(_keyUserId);
    String? userName = prefs.getString(_keyUserName);
    String? userAvatar = prefs.getString(_keyUserAvatar);

    // Si pas de profil, en créer un
    if (userId == null || userName == null || userAvatar == null) {
      userId = _generateUserId();
      userName = 'Utilisateur${Random().nextInt(9999)}';
      userAvatar = avatars[Random().nextInt(avatars.length)];
      
      await prefs.setString(_keyUserId, userId);
      await prefs.setString(_keyUserName, userName);
      await prefs.setString(_keyUserAvatar, userAvatar);
    }

    return {
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
    };
  }

  // Mettre à jour le profil
  Future<void> updateProfile(String userName, String userAvatar) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, userName);
    await prefs.setString(_keyUserAvatar, userAvatar);
  }

  // Obtenir l'ID utilisateur
  Future<String> getUserId() async {
    final profile = await getUserProfile();
    return profile['userId']!;
  }

  // Obtenir le nom utilisateur
  Future<String> getUserName() async {
    final profile = await getUserProfile();
    return profile['userName']!;
  }

  // Obtenir l'avatar
  Future<String> getUserAvatar() async {
    final profile = await getUserProfile();
    return profile['userAvatar']!;
  }
}