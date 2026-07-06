// ============================================================
//  Modele Plat
// ============================================================

class Ingredient {
  final String name;
  final double quantity;
  final String unit;

  Ingredient({required this.name, this.quantity = 0, this.unit = 'g'});

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        name: json['name'] ?? '',
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        unit: json['unit'] ?? 'g',
      );
}

class Plat {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String categoryId;
  final String categoryName;
  final double calories;
  final double preparationTime;
  final double mass;
  final List<Ingredient> ingredients;
  final List<String> garnitures;
  final Map<String, dynamic> nutritionalValues;
  final int likesCount;
  final int savesCount;
  final int consumesCount;
  final bool isLiked;
  final bool isSaved;
  final bool isConsumed;
  final bool canViewRecipe;
  final String? recipe;
  final List<String> consignes;

  Plat({
    required this.id,
    required this.name,
    this.description = '',
    this.imageUrl = '',
    this.categoryId = '',
    this.categoryName = '',
    this.calories = 0,
    this.preparationTime = 0,
    this.mass = 0,
    this.ingredients = const [],
    this.garnitures = const [],
    this.nutritionalValues = const {},
    this.likesCount = 0,
    this.savesCount = 0,
    this.consumesCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.isConsumed = false,
    this.canViewRecipe = false,
    this.recipe,
    this.consignes = const [],
  });

  // Copie le plat en modifiant quelques champs (mise a jour like/save/consomme).
  Plat copyWith({
    int? likesCount,
    int? savesCount,
    int? consumesCount,
    bool? isLiked,
    bool? isSaved,
    bool? isConsumed,
  }) {
    return Plat(
      id: id,
      name: name,
      description: description,
      imageUrl: imageUrl,
      categoryId: categoryId,
      categoryName: categoryName,
      calories: calories,
      preparationTime: preparationTime,
      mass: mass,
      ingredients: ingredients,
      garnitures: garnitures,
      nutritionalValues: nutritionalValues,
      likesCount: likesCount ?? this.likesCount,
      savesCount: savesCount ?? this.savesCount,
      consumesCount: consumesCount ?? this.consumesCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      isConsumed: isConsumed ?? this.isConsumed,
      canViewRecipe: canViewRecipe,
      recipe: recipe,
      consignes: consignes,
    );
  }

  factory Plat.fromJson(Map<String, dynamic> json) {
    // categoryId peut etre une chaine ou un objet peuple {_id, name, icon}
    String catId = '';
    String catName = '';
    final cat = json['categoryId'];
    if (cat is Map) {
      catId = cat['_id'] ?? '';
      catName = cat['name'] ?? '';
    } else if (cat is String) {
      catId = cat;
    }

    return Plat(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      categoryId: catId,
      categoryName: catName,
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      preparationTime: (json['preparationTime'] as num?)?.toDouble() ?? 0,
      mass: (json['mass'] as num?)?.toDouble() ?? 0,
      ingredients: (json['ingredients'] as List?)
              ?.map((e) => Ingredient.fromJson(e))
              .toList() ??
          [],
      garnitures: List<String>.from(json['garnitures'] ?? []),
      nutritionalValues: Map<String, dynamic>.from(json['nutritionalValues'] ?? {}),
      likesCount: json['likesCount'] ?? (json['likes'] as List?)?.length ?? 0,
      savesCount: json['savesCount'] ?? (json['saves'] as List?)?.length ?? 0,
      consumesCount: json['consumesCount'] ?? (json['consumes'] as List?)?.length ?? 0,
      isLiked: json['isLiked'] ?? false,
      isSaved: json['isSaved'] ?? false,
      isConsumed: json['isConsumed'] ?? false,
      canViewRecipe: json['canViewRecipe'] ?? false,
      recipe: json['recipe'],
      consignes: List<String>.from(json['consignes'] ?? []),
    );
  }
}
