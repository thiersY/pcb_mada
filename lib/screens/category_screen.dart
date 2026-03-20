import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/category.dart';
import '../models/amplifier_schema.dart';
import '../services/firebase_service.dart';
import '../widgets/schema_card.dart';
import '../widgets/loading_widget.dart';
import 'image_viewer_screen.dart';

class CategoryScreen extends StatefulWidget {
  final Category category;
  final bool showAllSchemas;

  const CategoryScreen({
    Key? key,
    required this.category,
    this.showAllSchemas = false,
  }) : super(key: key);

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> with SingleTickerProviderStateMixin {
  final FirebaseService _firebaseService = FirebaseService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // title: Text(widget.category.name),
        backgroundColor: const Color.fromRGBO(103, 58, 183, 1),
        foregroundColor: Colors.white,
        title: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.description), text: 'Schémas'),
            Tab(icon: Icon(Icons.memory), text: 'PCB'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSchemasList('schema'),
          _buildSchemasList('pcb'),
        ],
      ),
    );
  }

  Widget _buildSchemasList(String type) {
    return StreamBuilder<List<AmplifierSchema>>(
      stream: widget.showAllSchemas
          ? _firebaseService.getAllSchemas()
          : _firebaseService.getSchemasByCategory(widget.category.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return LoadingWidget(message: 'Chargement des ${type == 'schema' ? 'schémas' : 'PCB'}...');
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Erreur: ${snapshot.error}'),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  type == 'schema' ? Icons.description_outlined : Icons.memory_outlined,
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text('Aucun ${type == 'schema' ? 'schéma' : 'PCB'} disponible'),
              ],
            ),
          );
        }

        // Filtrer par type
        List<AmplifierSchema> schemas = snapshot.data!
            .where((s) => s.type == type)
            .toList();

        if (schemas.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  type == 'schema' ? Icons.description_outlined : Icons.memory_outlined,
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text('Aucun ${type == 'schema' ? 'schéma' : 'PCB'} dans cette catégorie'),
              ],
            ),
          );
        }

        return MasonryGridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          padding: const EdgeInsets.all(16),
          itemCount: schemas.length,
          itemBuilder: (context, index) {
            final schema = schemas[index];
            return SchemaCard(
              schema: schema,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ImageViewerScreen(schema: schema),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}