// ============================================================
//  Ecran Accueil : salutation, recherche, categories, feed
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/plat_provider.dart';
import '../widgets/plat_card.dart';
import '../widgets/notification_bell.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Charge les categories et les plats au premier affichage.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PlatProvider>();
      provider.loadCategories();
      provider.loadPlats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final platProvider = context.watch<PlatProvider>();
    final prenom = auth.user?.firstName;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => platProvider.loadPlats(),
          child: CustomScrollView(
            slivers: [
              // --- Entete pinned (se maintient) avec degrade transparent ---
              SliverAppBar(
                pinned: true,
                automaticallyImplyLeading: false,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                toolbarHeight: 138,
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    // Degrade doux de haut en bas, legerement transparent
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFFF8FAFC).withValues(alpha: 0.98),
                        const Color(0xFFF8FAFC).withValues(alpha: 0.82),
                        const Color(0xFFF8FAFC).withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.6, 1.0],
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  prenom != null ? 'Hello $prenom !!' : 'Bonjour !!',
                                  style: const TextStyle(
                                      fontSize: 22, fontWeight: FontWeight.bold),
                                ),
                                const Text(
                                  "Tu manges quoi aujourd'hui ?",
                                  style: TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          const NotificationBell(),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _searchField(platProvider),
                    ],
                  ),
                ),
              ),

              // --- Badges des categories ---
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _CategoryBadge(
                        label: 'Tout',
                        selected: platProvider.selectedCategory == 'all',
                        onTap: () => platProvider.selectCategory('all'),
                      ),
                      // Badges speciaux : Favoris et Sauvegardes (suivent "Tout")
                      _CategoryBadge(
                        label: 'Favoris',
                        selected: platProvider.selectedCategory == 'favoris',
                        onTap: () => auth.isLoggedIn
                            ? platProvider.selectCategory('favoris')
                            : context.push('/auth'),
                      ),
                      _CategoryBadge(
                        label: 'Sauvegardes',
                        selected: platProvider.selectedCategory == 'saved',
                        onTap: () => auth.isLoggedIn
                            ? platProvider.selectCategory('saved')
                            : context.push('/auth'),
                      ),
                      ...platProvider.categories.map(
                        (c) => _CategoryBadge(
                          label: c.name,
                          selected: platProvider.selectedCategory == c.id,
                          onTap: () => platProvider.selectCategory(c.id),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              // --- Feed de plats ---
              if (platProvider.loading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (platProvider.error != null)
                SliverFillRemaining(
                  child: _ErrorView(message: platProvider.error!),
                )
              else if (platProvider.plats.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: Text('Aucun plat trouve.')),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final plat = platProvider.plats[i];
                        return PlatCard(
                          plat: plat,
                          onTap: () => context.push('/plat/${plat.id}'),
                          onLike: () => auth.isLoggedIn
                              ? platProvider.toggleLike(plat.id)
                              : context.push('/auth'),
                          onSave: () => auth.isLoggedIn
                              ? platProvider.toggleSave(plat.id)
                              : context.push('/auth'),
                          onConsume: () => auth.isLoggedIn
                              ? platProvider.toggleConsume(plat.id)
                              : context.push('/auth'),
                        ).animate().fadeIn(duration: 300.ms, delay: (i * 60).ms).slideY(begin: 0.1);
                      },
                      childCount: platProvider.plats.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Barre de recherche avec suggestions en direct (comme Google).
  Widget _searchField(PlatProvider platProvider) {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue value) {
        final q = value.text.trim().toLowerCase();
        if (q.isEmpty) return const Iterable<String>.empty();
        final names = <String>{};
        for (final p in platProvider.plats) {
          if (p.name.toLowerCase().contains(q)) names.add(p.name);
        }
        return names.take(6);
      },
      onSelected: (selection) => platProvider.setSearch(selection),
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            hintText: 'Rechercher un plat...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              icon: const Icon(Icons.arrow_forward, color: AppTheme.primary),
              onPressed: () => platProvider.setSearch(controller.text),
            ),
          ),
          onChanged: (v) {
            if (v.trim().isEmpty) platProvider.setSearch('');
          },
          onSubmitted: (v) {
            platProvider.setSearch(v);
            onFieldSubmitted();
          },
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260, maxWidth: 360),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, i) {
                    final option = options.elementAt(i);
                    return ListTile(
                      leading: const Icon(Icons.search, size: 18, color: Colors.grey),
                      title: Text(option),
                      onTap: () => onSelected(option),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryBadge({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppTheme.primary : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppTheme.primary : const Color(0xFFE2E8F0),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
