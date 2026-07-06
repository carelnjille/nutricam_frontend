// ============================================================
//  Ecran Detail d'un plat
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../models/plat.dart';
import '../providers/auth_provider.dart';
import '../providers/plat_provider.dart';

class PlatDetailScreen extends StatefulWidget {
  final String platId;
  const PlatDetailScreen({super.key, required this.platId});

  @override
  State<PlatDetailScreen> createState() => _PlatDetailScreenState();
}

class _PlatDetailScreenState extends State<PlatDetailScreen> {
  Plat? _plat;
  bool _loading = true;
  bool _showRecipe = false;
  Map<String, dynamic>? _recipe;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final plat = await context.read<PlatProvider>().getPlat(widget.platId);
      setState(() {
        _plat = plat;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _onRecipeButton() async {
    final auth = context.read<AuthProvider>();
    // user simple => popup "Reserve au personnel"
    if (!(auth.user?.isPersonnel ?? false)) {
      _showReservedPopup();
      return;
    }
    // personnel / admin => charge la recette
    try {
      final recipe = await context.read<PlatProvider>().getRecipe(widget.platId);
      setState(() {
        _recipe = recipe;
        _showRecipe = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Recette indisponible.')));
      }
    }
  }

  void _showReservedPopup() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reserve au personnel'),
        content: const Text(
            'La recette et les consignes sont reservees au personnel. Changer de statut ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/settings');
            },
            child: const Text('Changer de statut'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_plat == null) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(
              onPressed: () => context.canPop() ? context.pop() : context.go('/home'))),
        body: const Center(child: Text('Plat introuvable.')),
      );
    }

    final plat = _plat!;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            leading: BackButton(
              color: Colors.white,
              onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: plat.imageUrl.isNotEmpty
                  ? Image.network(plat.imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(color: AppTheme.accent))
                  : Container(color: AppTheme.accent),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plat.name,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(children: [
                    _chip(Icons.local_fire_department, '${plat.calories.toInt()} kcal'),
                    const SizedBox(width: 8),
                    _chip(Icons.timer_outlined, '${plat.preparationTime.toInt()} min'),
                  ]),
                  const SizedBox(height: 16),
                  Text(plat.description,
                      style: const TextStyle(fontSize: 15, height: 1.5)),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _onRecipeButton,
                      icon: const Icon(Icons.menu_book),
                      label: const Text('Acceder a la recette'),
                    ),
                  ),

                  // --- Recette + consignes (si autorisee et affichee) ---
                  if (_showRecipe && _recipe != null) ...[
                    const SizedBox(height: 24),
                    const Text('Recette',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(_recipe!['recipe'] ?? '—'),
                    // Consignes affichees juste sous la recette
                    if ((_recipe!['consignes'] as List?)?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 18),
                      Row(
                        children: const [
                          Icon(Icons.checklist_rtl, size: 20, color: AppTheme.primary),
                          SizedBox(width: 6),
                          Text('Consignes',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...List<Widget>.from(
                        (_recipe!['consignes'] as List).map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 3),
                                  child: Icon(Icons.check_circle,
                                      size: 16, color: AppTheme.good),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text('$c')),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.barBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: AppTheme.primary),
        const SizedBox(width: 4),
        Text(text),
      ]),
    );
  }
}
