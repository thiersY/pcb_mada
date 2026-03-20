import 'package:flutter/material.dart';
import '../models/app_version.dart';
import '../services/update_service.dart';

class UpdateScreen extends StatefulWidget {
  final AppVersion appVersion;
  final bool forceUpdate;

  const UpdateScreen({
    Key? key,
    required this.appVersion,
    this.forceUpdate = false,
  }) : super(key: key);

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  final UpdateService _updateService = UpdateService();
  bool _isDownloading = false;
  double _downloadProgress = 0.0;

  Future<void> _startUpdate() async {
    setState(() {
      _isDownloading = true;
    });

    final success = await _updateService.downloadAndInstall(
      widget.appVersion,
      (progress) {
        setState(() {
          _downloadProgress = progress;
        });
      },
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('veuillez voir votre dossier download pour voir le fichier telecharger'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {
        _isDownloading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !widget.forceUpdate,
      child: Scaffold(
        appBar: widget.forceUpdate
            ? null
            : AppBar(
                title: const Text('Mise à jour disponible'),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icône
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.deepPurple[50],
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.system_update,
                  size: 60,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 32),

              // Titre
              Text(
                widget.forceUpdate
                    ? 'Mise à jour requise'
                    : 'Nouvelle version disponible',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Version
              Text(
                'Version ${widget.appVersion.version}',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Publié le ${widget.appVersion.releaseDate.day}/${widget.appVersion.releaseDate.month}/${widget.appVersion.releaseDate.year}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 32),

              // Changelog
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nouveautés :',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.appVersion.changelog,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Progress bar si téléchargement en cours
              if (_isDownloading) ...[
                LinearProgressIndicator(
                  value: _downloadProgress,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.deepPurple),
                ),
                const SizedBox(height: 16),
                Text(
                  'Téléchargement... ${(_downloadProgress * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(fontSize: 16),
                ),
              ] else ...[
                // Bouton de mise à jour
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _startUpdate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Mettre à jour maintenant',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                // Bouton "Plus tard" si pas obligatoire
                if (!widget.forceUpdate) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Plus tard'),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}