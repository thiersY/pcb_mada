import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class DownloadService {
  final Dio _dio = Dio();

  Future<String?> downloadImage(String url, String filename) async {
    try {
      // Demander la permission de stockage pour Android
      if (Platform.isAndroid) {
        var status = await Permission.storage.status;
        if (!status.isGranted) {
          status = await Permission.storage.request();
          if (!status.isGranted) {
            // Pour Android 13+, essayer les nouvelles permissions
            final photoStatus = await Permission.photos.request();
            if (!photoStatus.isGranted) {
              return null;
            }
          }
        }
      }

      // Obtenir le dossier de téléchargement
      Directory? directory;
      
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
        
        if (directory != null) {
          // Naviguer vers le dossier Download
          String newPath = "";
          List<String> paths = directory.path.split("/");
          for (int x = 1; x < paths.length; x++) {
            String folder = paths[x];
            if (folder != "Android") {
              newPath += "/$folder";
            } else {
              break;
            }
          }
          newPath = "$newPath/Download/AmplifierSchemas";
          directory = Directory(newPath);
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        return null;
      }

      // Créer le dossier s'il n'existe pas
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Chemin complet du fichier
      String filePath = '${directory.path}/$filename';

      // Télécharger le fichier
      await _dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100).toStringAsFixed(0);
            print('Téléchargement: $progress%');
          }
        },
      );

      return filePath;
    } catch (e) {
      print('Erreur de téléchargement: $e');
      return null;
    }
  }

  Future<bool> fileExists(String filename) async {
    try {
      Directory? directory;
      
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
        
        if (directory != null) {
          String newPath = "";
          List<String> paths = directory.path.split("/");
          for (int x = 1; x < paths.length; x++) {
            String folder = paths[x];
            if (folder != "Android") {
              newPath += "/$folder";
            } else {
              break;
            }
          }
          newPath = "$newPath/Download/AmplifierSchemas";
          directory = Directory(newPath);
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) return false;

      String filePath = '${directory.path}/$filename';
      return await File(filePath).exists();
    } catch (e) {
      return false;
    }
  }
}