class Category {
  final String id;
  final String name;
  final String icon;
  final int schemaCount;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    this.schemaCount = 0,
  });

  factory Category.fromFirestore(Map<String, dynamic> data, String id) {
    return Category(
      id: id,
      name: data['name'] ?? '',
      icon: data['icon'] ?? '🔊',
      schemaCount: data['schemaCount'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'icon': icon,
      'schemaCount': schemaCount,
    };
  }
}