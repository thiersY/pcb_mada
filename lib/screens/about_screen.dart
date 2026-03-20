import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/update_service.dart';
import 'update_screen.dart';
import 'feedback_screen.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final UpdateService _updateService = UpdateService();
  String _version = '';
  String _buildNumber = '';
  bool _checkingUpdate = false;

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _version = packageInfo.version;
      _buildNumber = packageInfo.buildNumber;
    });
  }

  Future<void> _checkForUpdates() async {
    setState(() => _checkingUpdate = true);
    final update = await _updateService.checkForUpdate();
    setState(() => _checkingUpdate = false);

    if (update != null && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UpdateScreen(
            appVersion: update,
            forceUpdate: update.forceUpdate,
          ),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✓ Vous avez la dernière version'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('À propos'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Logo et nom de l'app
          Center(
            child: Column(
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0), // Marge pour que le logo ne touche pas les bords
                      child: Image.asset(
                        'assets/images/logo.png', // <--- CHEMIN VERS VOTRE LOGO
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          // Icône de secours si l'image est manquante
                          return const Icon(
                            Icons.speaker,
                            size: 50,
                            color: Colors.deepPurple,
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'PCB MADA',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Version $_version (Build $_buildNumber)',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Section Développeur
          _buildSectionTitle('Développeur'),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.person, color: Colors.deepPurple),
                  title: Text('RAMISIHARISOA Rojolalaina Thierry'),
                  subtitle: Text('Développeur Principal'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.code, color: Colors.deepPurple),
                  title: Text('Framework'),
                  subtitle: Text('Flutter & Firebase'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section Mise à jour
          _buildSectionTitle('Mise à jour'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.system_update, color: Colors.deepPurple),
              title: const Text('Vérifier les mises à jour'),
              subtitle: const Text('Rechercher une nouvelle version'),
              trailing: _checkingUpdate
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: _checkingUpdate ? null : _checkForUpdates,
            ),
          ),
          const SizedBox(height: 24),

          // Section Feedback
          _buildSectionTitle('Votre avis compte'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.feedback, color: Colors.deepPurple),
              title: const Text('Envoyer un feedback'),
              subtitle: const Text('Aidez-nous à améliorer l\'application'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FeedbackScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Section Informations
          _buildSectionTitle('Informations'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info, color: Colors.deepPurple),
                  title: const Text('Politique de confidentialité'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Action future
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description, color: Colors.deepPurple),
                  title: const Text('Conditions d\'utilisation'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Action future
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.facebook_outlined, color: Colors.deepPurple),
                  title: const Text('Page facebook'),
                  subtitle: const Text('RAMSI électronique'),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () async {
                    final url = Uri.parse('https://www.facebook.com/profile.php?id=100086887457462&locale=fr_FR');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Copyright
          Center(
            child: Column(
              children: [
                Text(
                  '© ${DateTime.now().year} Ampli audio malagasy',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tous droits réservés',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Fait avec ❤️ à Madagascar 🇲🇬',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple,
        ),
      ),
    );
  }
}