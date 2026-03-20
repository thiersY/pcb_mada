import 'package:cloud_firestore/cloud_firestore.dart';

class AppVersion {
  final String version;
  final int versionCode;
  final String downloadUrl;
  final String changelog;
  final bool forceUpdate;
  final DateTime releaseDate;

  AppVersion({
    required this.version,
    required this.versionCode,
    required this.downloadUrl,
    required this.changelog,
    this.forceUpdate = false,
    required this.releaseDate,
  });

  factory AppVersion.fromFirestore(Map<String, dynamic> data) {
    return AppVersion(
      version: data['version'] ?? '1.0.2',
      versionCode: data['versionCode'] ?? 1,
      downloadUrl: data['downloadUrl'] ?? '',
      changelog: data['changelog'] ?? '',
      forceUpdate: data['forceUpdate'] ?? false,
      releaseDate: (data['releaseDate'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'version': version,
      'versionCode': versionCode,
      'downloadUrl': downloadUrl,
      'changelog': changelog,
      'forceUpdate': forceUpdate,
      'releaseDate': Timestamp.fromDate(releaseDate),
    };
  }
}