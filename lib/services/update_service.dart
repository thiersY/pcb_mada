import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:open_file/open_file.dart';
import '../models/app_version.dart';

class UpdateService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Dio _dio = Dio();

  // Obtenir la version actuelle de l'app
  Future<Map<String, dynamic>> getCurrentVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return {
      'version': packageInfo.version,
      'versionCode': int.parse(packageInfo.buildNumber),
      'appName': packageInfo.appName,
    };
  }

  // Vérifier s'il y a une mise à jour disponible
  Future<AppVersion?> checkForUpdate() async {
    try {
      final currentVersion = await getCurrentVersion();
      final currentVersionCode = currentVersion['versionCode'] as int;

      // Récupérer la dernière version depuis Firestore
      final doc = await _firestore.collection('app_config').doc('latest_version').get();

      if (!doc.exists) {
        return null;
      }

      final latestVersion = AppVersion.fromFirestore(doc.data()!);

      // Comparer les versions
      if (latestVersion.versionCode > currentVersionCode) {
        return latestVersion;
      }

      return null;
    } catch (e) {
      print('Erreur vérification mise à jour: $e');
      return null;
    }
  }

  // Télécharger et installer la mise à jour
  Future<bool> downloadAndInstall(
    AppVersion appVersion,
    Function(double)? onProgress,
  ) async {
    try {
      print('🚀 Début du téléchargement...');
      print('📍 URL: ${appVersion.downloadUrl}');
      
      // Obtenir le dossier de téléchargement
      final dir = await getExternalStorageDirectory();
      if (dir == null) {
        print('❌ Impossible d\'obtenir le dossier de téléchargement');
        return false;
      }

      // Créer un dossier Download dans le stockage externe
      String newPath = "";
      List<String> paths = dir.path.split("/");
      for (int x = 1; x < paths.length; x++) {
        String folder = paths[x];
        if (folder != "Android") {
          newPath += "/$folder";
        } else {
          break;
        }
      }
      newPath = "$newPath/Download";
      final downloadDir = Directory(newPath);
      
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
        print('📁 Dossier créé: $newPath');
      }

      final savePath = '${downloadDir.path}/amplifier_update.apk';
      print('💾 Chemin de sauvegarde: $savePath');

      // Supprimer l'ancien fichier s'il existe
      final file = File(savePath);
      if (await file.exists()) {
        await file.delete();
        print('🗑️ Ancien fichier supprimé');
      }

      // Configuration Dio pour Google Drive
      final dio = Dio(BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
        validateStatus: (status) => status! < 500,
      ));

      // Télécharger le fichier APK
      final response = await dio.download(
        appVersion.downloadUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1 && onProgress != null) {
            final progress = received / total;
            onProgress(progress);
            print('📥 Téléchargement: ${(progress * 100).toStringAsFixed(0)}%');
          }
        },
        options: Options(
          headers: {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
          },
          responseType: ResponseType.bytes,
        ),
      );

      print('✅ Statut téléchargement: ${response.statusCode}');

      // Vérifier que le fichier existe et a une taille > 0
      if (await file.exists()) {
        final fileSize = await file.length();
        print('📦 Taille du fichier: ${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB');
        
        if (fileSize < 1000) {
          print('❌ Fichier trop petit - probablement une erreur HTML');
          return false;
        }
      } else {
        print('❌ Le fichier n\'existe pas après téléchargement');
        return false;
      }

      // Ouvrir l'installateur Android
      if (Platform.isAndroid) {
        print('📲 Ouverture de l\'installateur...');
        final result = await OpenFile.open(savePath);
        print('📋 Résultat: ${result.type} - ${result.message}');
        
        if (result.type == ResultType.done) {
          print('✅ Installation lancée avec succès');
          return true;
        } else {
          print('⚠️ Problème d\'ouverture: ${result.message}');
          return false;
        }
      }

      return false;
    } catch (e, stackTrace) {
      print('❌ Erreur téléchargement/installation: $e');
      print('📚 Stack trace: $stackTrace');
      return false;
    }
  }

  // Vérification automatique au démarrage
  Future<void> autoCheckUpdate() async {
    final update = await checkForUpdate();
    if (update != null) {
      print('Mise à jour disponible: ${update.version}');
    }
  }
}