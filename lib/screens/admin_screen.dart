// ============================================================
//  Espace Administrateur - sections pro, colorees et espacees
//  - statistiques
//  - demandes de statut
//  - categories / garnitures / boissons
//  - gestion des plats (recherche, image, ajout, modification, suppression)
// ============================================================
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../config/theme.dart';
import '../services/api_service.dart';
import '../providers/plat_provider.dart';
import '../models/category.dart';
import '../models/plat.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  Map<String, dynamic>? _stats;
  List<dynamic> _requests = [];
  List<String> _garnitures = [];
  List<String> _boissons = [];
  String _platSearch = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final platProvider = context.read<PlatProvider>();
    try {
      final stats = await ApiService.instance.dio.get('/admin/stats');
      final reqs = await ApiService.instance.dio.get('/admin/status-requests');
      final settings = await ApiService.instance.dio.get('/settings');
      await platProvider.loadPlats();
      await platProvider.loadCategories();
      if (!mounted) return;
      setState(() {
        _stats = Map<String, dynamic>.from(stats.data);
        _requests = reqs.data['demandes'] ?? [];
        _garnitures = List<String>.from(settings.data['garnitures'] ?? []);
        _boissons = List<String>.from(settings.data['boissons'] ?? []);
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ApiService.instance.dio.put('/settings', data: {
        'garnitures': _garnitures,
        'boissons': _boissons,
      });
      messenger.showSnackBar(const SnackBar(content: Text('Listes enregistrees')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ApiService.parseError(e))));
    }
  }

  Future<void> _addCategory(String name) async {
    final messenger = ScaffoldMessenger.of(context);
    final platProvider = context.read<PlatProvider>();
    try {
      await ApiService.instance.dio.post('/categories', data: {'name': name});
      await platProvider.loadCategories();
      messenger.showSnackBar(SnackBar(content: Text('Categorie "$name" creee')));
      setState(() {});
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ApiService.parseError(e))));
    }
  }

  Future<void> _deleteCategory(String id) async {
    final messenger = ScaffoldMessenger.of(context);
    final platProvider = context.read<PlatProvider>();
    try {
      await ApiService.instance.dio.delete('/categories/$id');
      await platProvider.loadCategories();
      messenger.showSnackBar(const SnackBar(content: Text('Categorie supprimee')));
      setState(() {});
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ApiService.parseError(e))));
    }
  }

  Future<void> _handleRequest(String id, String action) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ApiService.instance.dio
          .put('/admin/status-requests/$id', data: {'action': action});
      messenger.showSnackBar(SnackBar(
          content: Text(action == 'approve' ? 'Demande acceptee' : 'Demande refusee')));
      _load();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ApiService.parseError(e))));
    }
  }

  // Supprime un plat apres confirmation.
  Future<void> _deletePlat(Plat plat) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer le plat'),
        content: Text('Supprimer definitivement "${plat.name}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.bad),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final platProvider = context.read<PlatProvider>();
    try {
      await ApiService.instance.dio.delete('/plats/${plat.id}');
      await platProvider.loadPlats();
      messenger.showSnackBar(const SnackBar(content: Text('Plat supprime')));
      setState(() {});
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(ApiService.parseError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final allPlats = context.watch<PlatProvider>().plats;
    final plats = _platSearch.isEmpty
        ? allPlats
        : allPlats
            .where((p) => p.name.toLowerCase().contains(_platSearch.toLowerCase()))
            .toList();
    final categories = context.watch<PlatProvider>().categories;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Espace Administrateur',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        onPressed: () => _showPlatForm(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un plat'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                children: [
                  // --- Statistiques ---
                  Row(children: [
                    _statCard('Utilisateurs', _stats?['users'] ?? 0, Icons.people,
                        AppTheme.info),
                    const SizedBox(width: 12),
                    _statCard('Personnel', _stats?['personnel'] ?? 0, Icons.badge,
                        AppTheme.secondary),
                    const SizedBox(width: 12),
                    _statCard('Admins', _stats?['admins'] ?? 0, Icons.shield,
                        AppTheme.primary),
                  ]),
                  const SizedBox(height: 20),

                  // --- Demandes de statut ---
                  _section(
                    title: 'Demandes de statut',
                    icon: Icons.how_to_reg,
                    color: AppTheme.amber,
                    child: _requests.isEmpty
                        ? const Text('Aucune demande en attente.',
                            style: TextStyle(color: Colors.grey))
                        : Column(
                            children: _requests.map((r) {
                              final u = r['userId'] ?? {};
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: ListTile(
                                  title: Text('${u['firstName'] ?? ''} ${u['lastName'] ?? ''}'),
                                  subtitle: Text(
                                      '${u['email'] ?? ''}\nDemande : ${r['requestedStatus']}'),
                                  isThreeLine: true,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.check_circle,
                                            color: AppTheme.good),
                                        onPressed: () => _handleRequest(r['_id'], 'approve'),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.cancel, color: AppTheme.bad),
                                        onPressed: () => _handleRequest(r['_id'], 'reject'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),

                  // --- Categories ---
                  _section(
                    title: 'Categories',
                    icon: Icons.category,
                    color: AppTheme.secondary,
                    trailing: TextButton.icon(
                      onPressed: _showAddCategory,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Ajouter'),
                    ),
                    child: categories.isEmpty
                        ? const Text('Aucune categorie.', style: TextStyle(color: Colors.grey))
                        : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: categories
                                .map((c) => Chip(
                                      label: Text(c.name),
                                      onDeleted: () => _deleteCategory(c.id),
                                      backgroundColor: AppTheme.secondary.withValues(alpha: 0.1),
                                    ))
                                .toList(),
                          ),
                  ),

                  // --- Garnitures & Boissons ---
                  _section(
                    title: 'Garnitures & Boissons',
                    icon: Icons.restaurant_menu,
                    color: AppTheme.good,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _bubbleEditor(
                          title: 'Garnitures',
                          items: _garnitures,
                          onChanged: () => setState(() {}),
                        ),
                        const SizedBox(height: 16),
                        _bubbleEditor(
                          title: 'Boissons',
                          items: _boissons,
                          onChanged: () => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.good),
                            onPressed: _saveSettings,
                            icon: const Icon(Icons.save),
                            label: const Text('Enregistrer garnitures & boissons'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // --- Gestion des plats ---
                  _section(
                    title: 'Gerer les plats',
                    icon: Icons.dinner_dining,
                    color: AppTheme.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Recherche
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'Rechercher un plat...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          onChanged: (v) => setState(() => _platSearch = v),
                        ),
                        const SizedBox(height: 12),
                        if (plats.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text('Aucun plat.', style: TextStyle(color: Colors.grey)),
                          )
                        else
                          ...plats.map((p) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: ListTile(
                                  // Vignette : image du plat si presente, sinon icone
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: SizedBox(
                                      width: 48,
                                      height: 48,
                                      child: p.imageUrl.isNotEmpty
                                          ? Image.network(p.imageUrl, fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => _thumbFallback())
                                          : _thumbFallback(),
                                    ),
                                  ),
                                  title: Text(p.name,
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                  subtitle: Text('${p.calories.toInt()} kcal'
                                      '${p.categoryName.isNotEmpty ? ' • ${p.categoryName}' : ''}'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: AppTheme.primary),
                                        tooltip: 'Modifier',
                                        onPressed: () => _showPlatForm(context, p),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: AppTheme.bad),
                                        tooltip: 'Supprimer',
                                        onPressed: () => _deletePlat(p),
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _thumbFallback() => Container(
        color: AppTheme.barBackground,
        child: const Icon(Icons.restaurant, color: AppTheme.accent),
      );

  // Section encadree, coloree et espacee (style pro)
  Widget _section({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tete colore
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                ),
                ?trailing,
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _bubbleEditor({
    required String title,
    required List<String> items,
    required VoidCallback onChanged,
  }) {
    final input = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: TextField(
              controller: input,
              decoration: InputDecoration(hintText: 'Ajouter une ${title.toLowerCase()}...'),
              onSubmitted: (v) {
                if (v.trim().isNotEmpty) {
                  items.add(v.trim());
                  onChanged();
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle, color: AppTheme.primary),
            onPressed: () {
              if (input.text.trim().isNotEmpty) {
                items.add(input.text.trim());
                onChanged();
              }
            },
          ),
        ]),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items
              .map((e) => Chip(
                    label: Text(e),
                    onDeleted: () {
                      items.remove(e);
                      onChanged();
                    },
                    backgroundColor: AppTheme.barBackground,
                  ))
              .toList(),
        ),
      ],
    );
  }

  void _showAddCategory() {
    final name = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nouvelle categorie'),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nom de la categorie'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (name.text.trim().isNotEmpty) {
                Navigator.pop(dialogContext);
                _addCategory(name.text.trim());
              }
            },
            child: const Text('Creer'),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, int value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text('$value',
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  // --- Formulaire d'ajout / modification de plat ---
  void _showPlatForm(BuildContext context, Plat? existing) {
    final platProvider = context.read<PlatProvider>();
    if (platProvider.categories.isEmpty) platProvider.loadCategories();

    final isEdit = existing != null;
    final name = TextEditingController(text: existing?.name ?? '');
    final calories =
        TextEditingController(text: existing != null ? '${existing.calories.toInt()}' : '');
    final prepTime = TextEditingController(
        text: existing != null ? '${existing.preparationTime.toInt()}' : '');
    final mass =
        TextEditingController(text: existing != null ? '${existing.mass.toInt()}' : '');
    final description = TextEditingController(text: existing?.description ?? '');
    final recipe = TextEditingController(text: existing?.recipe ?? '');
    final ingredientInput = TextEditingController();
    final consigneInput = TextEditingController();
    final List<String> ingredients =
        existing?.ingredients.map((i) => '${i.name} (${i.quantity.toInt()}${i.unit})').toList() ?? [];
    final List<String> consignes = List<String>.from(existing?.consignes ?? []);
    Map<String, dynamic> nutritionalValues =
        Map<String, dynamic>.from(existing?.nutritionalValues ?? {});
    String imageUrl = existing?.imageUrl ?? '';
    Category? selectedCat;
    if (existing != null) {
      for (final c in platProvider.categories) {
        if (c.id == existing.categoryId) {
          selectedCat = c;
          break;
        }
      }
    }
    bool aiLoading = false;
    bool imgLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Text(isEdit ? 'Modifier le plat' : 'Ajouter un plat',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 20),

                // --- Image du plat (affichee sur l'accueil) ---
                GestureDetector(
                  onTap: imgLoading
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(sheetContext);
                          final picker = ImagePicker();
                          final picked =
                              await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                          if (picked == null) return;
                          final Uint8List bytes = await picked.readAsBytes();
                          setSheet(() => imgLoading = true);
                          try {
                            final form = FormData.fromMap({
                              'image': MultipartFile.fromBytes(bytes, filename: picked.name),
                            });
                            final res = await ApiService.instance.dio
                                .post('/plats/upload-image', data: form);
                            setSheet(() {
                              imageUrl = res.data['imageUrl'] ?? '';
                              imgLoading = false;
                            });
                          } catch (e) {
                            setSheet(() => imgLoading = false);
                            messenger.showSnackBar(
                                SnackBar(content: Text(ApiService.parseError(e))));
                          }
                        },
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: AppTheme.barBackground.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.accent),
                      image: imageUrl.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(imageUrl), fit: BoxFit.cover)
                          : null,
                    ),
                    child: imgLoading
                        ? const Center(child: CircularProgressIndicator())
                        : imageUrl.isEmpty
                            ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_outlined,
                                      size: 36, color: AppTheme.accent),
                                  SizedBox(height: 6),
                                  Text('Ajouter une image (affichee sur l\'accueil)',
                                      style: TextStyle(color: AppTheme.accent)),
                                ],
                              )
                            : null,
                  ),
                ),
                const SizedBox(height: 14),

                _f(name, 'Nom du plat'),
                DropdownButtonFormField<Category>(
                  initialValue: selectedCat,
                  decoration: const InputDecoration(labelText: 'Categorie (optionnel)'),
                  items: platProvider.categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) => setSheet(() => selectedCat = v),
                ),
                const SizedBox(height: 10),
                _f(recipe, 'Recette (pour la generation automatique)', lines: 3),

                // --- Generation automatique de la fiche ---
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: aiLoading
                        ? const SizedBox(
                            width: 22, height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.auto_awesome, color: AppTheme.primary),
                    title: const Text('Generer la fiche automatiquement'),
                    subtitle: const Text('Description, masse, ingredients, nutriments'),
                    onTap: aiLoading
                        ? null
                        : () async {
                            if (recipe.text.trim().isEmpty) {
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                const SnackBar(content: Text('Ecris d\'abord la recette.')));
                              return;
                            }
                            setSheet(() => aiLoading = true);
                            final messenger = ScaffoldMessenger.of(sheetContext);
                            try {
                              final res = await ApiService.instance.dio.post(
                                '/plats/generate-details',
                                data: {'name': name.text, 'recipe': recipe.text},
                              );
                              final d = res.data;
                              setSheet(() {
                                if (d['description'] != null) description.text = d['description'];
                                if (d['mass'] != null) mass.text = '${d['mass']}';
                                if (d['preparationTime'] != null) {
                                  prepTime.text = '${d['preparationTime']}';
                                }
                                if (d['calories'] != null) calories.text = '${d['calories']}';
                                if (d['nutritionalValues'] != null) {
                                  nutritionalValues =
                                      Map<String, dynamic>.from(d['nutritionalValues']);
                                }
                                ingredients.clear();
                                for (final ing in (d['ingredients'] as List? ?? [])) {
                                  ingredients.add(
                                      '${ing['name']} (${ing['quantity']}${ing['unit']})');
                                }
                                aiLoading = false;
                              });
                              messenger.showSnackBar(
                                  const SnackBar(content: Text('Fiche generee')));
                            } catch (e) {
                              setSheet(() => aiLoading = false);
                              messenger.showSnackBar(
                                  SnackBar(content: Text(ApiService.parseError(e))));
                            }
                          },
                  ),
                ),

                _f(description, 'Description', lines: 3),
                Row(children: [
                  Expanded(child: _f(calories, 'Calories (kcal)', number: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _f(prepTime, 'Temps (min)', number: true)),
                ]),
                _f(mass, 'Masse (g)', number: true),
                const SizedBox(height: 6),

                // --- Ingredients (bulles) ---
                _bubbleInput('Ingredient', ingredientInput, ingredients, setSheet),

                const SizedBox(height: 14),
                // --- Consignes (bulles, affichees sous la recette) ---
                _bubbleInput('Consigne', consigneInput, consignes, setSheet),

                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(sheetContext);
                    final navigator = Navigator.of(sheetContext);
                    if (name.text.isEmpty) {
                      messenger.showSnackBar(
                          const SnackBar(content: Text('Le nom du plat est obligatoire.')));
                      return;
                    }
                    final payload = {
                      'name': name.text.trim(),
                      'categoryId': selectedCat?.id ?? '',
                      'description': description.text,
                      'imageUrl': imageUrl,
                      'calories': double.tryParse(calories.text) ?? 0,
                      'preparationTime': double.tryParse(prepTime.text) ?? 0,
                      'mass': double.tryParse(mass.text) ?? 0,
                      'recipe': recipe.text,
                      'consignes': consignes,
                      'ingredients': ingredients.map((e) => {'name': e}).toList(),
                      if (nutritionalValues.isNotEmpty) 'nutritionalValues': nutritionalValues,
                    };
                    try {
                      if (isEdit) {
                        await ApiService.instance.dio.put('/plats/${existing.id}', data: payload);
                      } else {
                        await ApiService.instance.dio.post('/plats', data: payload);
                      }
                      navigator.pop();
                      messenger.showSnackBar(SnackBar(
                          content: Text(isEdit ? 'Plat modifie' : 'Plat ajoute')));
                      if (mounted) platProvider.loadPlats();
                    } catch (e) {
                      messenger.showSnackBar(SnackBar(content: Text(ApiService.parseError(e))));
                    }
                  },
                  child: Text(isEdit ? 'Enregistrer les modifications' : 'Enregistrer le plat'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Champ + bouton d'ajout de bulles (ingredients / consignes)
  Widget _bubbleInput(
    String label,
    TextEditingController input,
    List<String> items,
    void Function(void Function()) setSheet,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(
            child: TextField(
              controller: input,
              decoration: InputDecoration(labelText: label),
              onSubmitted: (v) {
                if (v.trim().isNotEmpty) {
                  setSheet(() => items.add(v.trim()));
                  input.clear();
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle, color: AppTheme.primary),
            onPressed: () {
              if (input.text.trim().isNotEmpty) {
                setSheet(() => items.add(input.text.trim()));
                input.clear();
              }
            },
          ),
        ]),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: items
              .map((e) => Chip(
                    label: Text(e),
                    onDeleted: () => setSheet(() => items.remove(e)),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _f(TextEditingController c, String label, {bool number = false, int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        maxLines: lines,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
