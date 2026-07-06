// ============================================================
//  Modele Category
// ============================================================

class Category {
  final String id;
  final String name;
  final String description;
  final String icon;

  Category({
    required this.id,
    required this.name,
    this.description = '',
    this.icon = '',
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '',
    );
  }
}
