import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../models/category.dart';
import '../services/firebase_service.dart';
import '../services/update_service.dart';
import '../widgets/category_card.dart';
import '../widgets/loading_widget.dart';
import 'category_screen.dart';
import 'news_screen.dart';
import 'search_screen.dart';
import 'chat_screen.dart';
import 'about_screen.dart';
import 'update_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final UpdateService _updateService = UpdateService();
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  int _selectedIndex = 0;
  bool _isOnline = true;
  Map<String, int>? _stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
    _checkConnection();
    _checkForUpdates();
  }

  Future<void> _checkForUpdates() async {
    // Attendre 3 secondes après le démarrage
    await Future.delayed(const Duration(seconds: 3));
    
    final update = await _updateService.checkForUpdate();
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
    }
  }

  Future<void> _loadStats() async {
    try {
      final stats = await _firebaseService.getStats();
      if (mounted) {
        setState(() {
          _stats = stats;
        });
      }
    } catch (e) {
      print('Erreur de chargement des stats: $e');
    }
  }

  void _checkConnection() {
    _firebaseService.isConnected().listen((connected) {
      if (mounted) {
        setState(() {
          _isOnline = connected;
        });
      }
    });
  }

  Future<void> _onRefresh() async {
    try {
      await _firebaseService.refreshCategories();
      await _firebaseService.refreshSchemas();
      await _loadStats();
      _refreshController.refreshCompleted();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Données mises à jour'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      _refreshController.refreshFailed();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget currentScreen;
    String title;
    
    switch (_selectedIndex) {
      case 0:
        currentScreen = _buildCategoriesView();
        title = 'Catégories';
        break;
      case 1:
        currentScreen = const NewsScreen();
        title = 'Nouveautés';
        break;
      case 2:
        currentScreen = const SearchScreen();
        title = 'Rechercher';
        break;
      case 3:
        currentScreen = const ChatScreen();
        title = 'Discussion';
        break;
      case 4:
        currentScreen = _buildAllSchemasView();
        title = 'Tous les schémas';
        break;
      default:
        currentScreen = _buildCategoriesView();
        title = 'Catégories';
    }
    
    return Scaffold(
      appBar: _selectedIndex == 3 ? null : AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            if (_stats != null && _selectedIndex == 0)
              Text(
                '${_stats!['categories']} catégories • ${_stats!['schemas']} schémas',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
              ),
          ],
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Bouton À propos
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Row(
                children: [
                  Icon(
                    _isOnline ? Icons.cloud_done : Icons.cloud_off,
                    size: 20,
                    color: _isOnline ? Colors.greenAccent : Colors.orange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _isOnline ? 'En ligne' : 'Hors ligne',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: currentScreen,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Catégories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.new_releases),
            label: 'Nouveautés',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Rechercher',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            label: 'Tous',
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesView() {
    return StreamBuilder<List<Category>>(
      stream: _firebaseService.getCategories(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const LoadingWidget(message: 'Chargement des catégories...');
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Erreur: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _onRefresh,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return SmartRefresher(
            controller: _refreshController,
            onRefresh: _onRefresh,
            child: const SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: 500,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.category_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Aucune catégorie disponible'),
                      SizedBox(height: 8),
                      Text(
                        'Tirez vers le bas pour actualiser',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final categories = snapshot.data!;

        return SmartRefresher(
          controller: _refreshController,
          onRefresh: _onRefresh,
          header: const WaterDropHeader(),
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return CategoryCard(
                category: category,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CategoryScreen(category: category),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAllSchemasView() {
    return CategoryScreen(
      category: Category(
        id: 'all',
        name: 'Tous les schémas',
        icon: '📋',
      ),
      showAllSchemas: true,
    );
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }
}