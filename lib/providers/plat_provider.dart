// ============================================================
//  Provider des plats et categories
// ============================================================
import 'package:flutter/material.dart';
import '../models/plat.dart';
import '../models/category.dart';
import '../services/api_service.dart';

class PlatProvider extends ChangeNotifier {
  final _dio = ApiService.instance.dio;

  List<Plat> _plats = [];
  List<Category> _categories = [];
  String _selectedCategory = 'all'; // 'all' = Tout
  String _search = '';
  bool _loading = false;
  String? _error;

  List<Plat> get plats => _plats;
  List<Category> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadCategories() async {
    try {
      final res = await _dio.get('/categories');
      _categories = (res.data['categories'] as List)
          .map((e) => Category.fromJson(e))
          .toList();
      notifyListeners();
    } catch (e) {
      _error = ApiService.parseError(e);
      notifyListeners();
    }
  }

  Future<void> loadPlats() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final params = <String, dynamic>{};
      if (_selectedCategory != 'all') params['category'] = _selectedCategory;
      if (_search.isNotEmpty) params['search'] = _search;

      final res = await _dio.get('/plats', queryParameters: params);
      _plats = (res.data['plats'] as List).map((e) => Plat.fromJson(e)).toList();
    } catch (e) {
      _error = ApiService.parseError(e);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void selectCategory(String categoryId) {
    _selectedCategory = categoryId;
    loadPlats();
  }

  void setSearch(String value) {
    _search = value;
    loadPlats();
  }

  // Detail d'un plat (avec recette si autorise)
  Future<Plat> getPlat(String id) async {
    final res = await _dio.get('/plats/$id');
    return Plat.fromJson(res.data['plat']);
  }

  // Recette + protocole (personnel / admin)
  Future<Map<String, dynamic>> getRecipe(String id) async {
    final res = await _dio.get('/plats/$id/recipe');
    return Map<String, dynamic>.from(res.data);
  }

  // Aimer / ne plus aimer, avec mise a jour en direct du compteur.
  Future<void> toggleLike(String id) async {
    final res = await _dio.post('/plats/$id/like');
    _applyToggle(id, liked: res.data['liked'], likesCount: res.data['likesCount']);
  }

  // Sauvegarder / retirer, avec mise a jour en direct.
  Future<void> toggleSave(String id) async {
    final res = await _dio.post('/plats/$id/save');
    _applyToggle(id, saved: res.data['saved'], savesCount: res.data['savesCount']);
  }

  // Marquer / demarquer comme consomme, avec mise a jour en direct.
  Future<void> toggleConsume(String id) async {
    final res = await _dio.post('/plats/$id/consume');
    _applyToggle(id, consumed: res.data['consumed'], consumesCount: res.data['consumesCount']);
  }

  void _applyToggle(String id,
      {bool? liked, int? likesCount, bool? saved, int? savesCount,
      bool? consumed, int? consumesCount}) {
    final index = _plats.indexWhere((p) => p.id == id);
    if (index >= 0) {
      _plats[index] = _plats[index].copyWith(
        isLiked: liked,
        likesCount: likesCount,
        isSaved: saved,
        savesCount: savesCount,
        isConsumed: consumed,
        consumesCount: consumesCount,
      );
      notifyListeners();
    }
    // Sur les filtres Favoris/Sauvegardes, on recharge pour refleter le retrait.
    if (_selectedCategory == 'favoris' || _selectedCategory == 'saved') {
      loadPlats();
    }
  }

  // --- Reglages globaux : garnitures et boissons ---
  List<String> garnitures = [];
  List<String> boissons = [];

  Future<void> loadSettings() async {
    try {
      final res = await _dio.get('/settings');
      garnitures = List<String>.from(res.data['garnitures'] ?? []);
      boissons = List<String>.from(res.data['boissons'] ?? []);
      notifyListeners();
    } catch (_) {
      // listes vides en cas d'echec
    }
  }
}
