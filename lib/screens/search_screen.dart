import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/amplifier_schema.dart';
import '../services/firebase_service.dart';
import '../widgets/schema_card.dart';
import 'image_viewer_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final TextEditingController _searchController = TextEditingController();
  List<AmplifierSchema> _allSchemas = [];
  List<AmplifierSchema> _filteredSchemas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllSchemas();
  }

  Future<void> _loadAllSchemas() async {
    setState(() => _isLoading = true);
    
    _firebaseService.getAllSchemas().listen((schemas) {
      setState(() {
        _allSchemas = schemas;
        _filteredSchemas = schemas;
        _isLoading = false;
      });
    });
  }

  void _searchSchemas(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredSchemas = _allSchemas;
      } else {
        _filteredSchemas = _allSchemas.where((schema) {
          final titleMatch = schema.title.toLowerCase().contains(query.toLowerCase());
          final descMatch = schema.description.toLowerCase().contains(query.toLowerCase());
          final tagsMatch = schema.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()));
          return titleMatch || descMatch || tagsMatch;
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Rechercher'),
      //   backgroundColor: Colors.deepPurple,
      //   foregroundColor: Colors.white,
      // ),
      body: Column(
        children: [
          // Barre de recherche
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.deepPurple[50],
            child: TextField(
              controller: _searchController,
              onChanged: _searchSchemas,
              decoration: InputDecoration(
                hintText: 'Rechercher un schéma ou PCB...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _searchSchemas('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          
          // Résultats
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredSchemas.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _searchController.text.isEmpty
                                  ? Icons.search
                                  : Icons.search_off,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchController.text.isEmpty
                                  ? 'Entrez un terme de recherche'
                                  : 'Aucun résultat trouvé',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              '${_filteredSchemas.length} résultat(s)',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Expanded(
                            child: MasonryGridView.count(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _filteredSchemas.length,
                              itemBuilder: (context, index) {
                                final schema = _filteredSchemas[index];
                                return SchemaCard(
                                  schema: schema,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ImageViewerScreen(schema: schema),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}