// ============================================================
//  Carte d'un plat (feed de l'accueil) - design soft & pro
// ============================================================
import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/plat.dart';

class PlatCard extends StatelessWidget {
  final Plat plat;
  final VoidCallback onTap;
  final VoidCallback? onLike;
  final VoidCallback? onSave;
  final VoidCallback? onConsume;

  const PlatCard({
    super.key,
    required this.plat,
    required this.onTap,
    this.onLike,
    this.onSave,
    this.onConsume,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              spreadRadius: 1,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Image + overlay categorie + kcal ---
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  child: SizedBox(
                    height: 172,
                    width: double.infinity,
                    child: plat.imageUrl.isNotEmpty
                        ? Image.network(
                            plat.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _placeholder(),
                          )
                        : _placeholder(),
                  ),
                ),
                // Degrade sombre en bas pour la lisibilite
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.15),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (plat.categoryName.isNotEmpty)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        plat.categoryName,
                        style: const TextStyle(
                            color: AppTheme.primaryDark,
                            fontSize: 11,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      '${plat.calories.toInt()} kcal',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            // --- Infos ---
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom a gauche, temps a l'oppose (a droite)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          plat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.timer_outlined, size: 15, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${plat.preparationTime.toInt()} min',
                          style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  // --- Actions : consomme (gauche) | like (milieu) | save (droite) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ActionButton(
                        icon: plat.isConsumed ? Icons.restaurant : Icons.restaurant_outlined,
                        count: plat.consumesCount,
                        active: plat.isConsumed,
                        activeColor: AppTheme.good,
                        onTap: onConsume,
                      ),
                      _ActionButton(
                        icon: plat.isLiked ? Icons.favorite : Icons.favorite_border,
                        count: plat.likesCount,
                        active: plat.isLiked,
                        activeColor: AppTheme.bad,
                        onTap: onLike,
                      ),
                      _ActionButton(
                        icon: plat.isSaved ? Icons.bookmark : Icons.bookmark_border,
                        count: plat.savesCount,
                        active: plat.isSaved,
                        activeColor: AppTheme.info,
                        onTap: onSave,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        color: AppTheme.barBackground,
        child: const Center(
          child: Icon(Icons.restaurant, size: 48, color: AppTheme.accent),
        ),
      );
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final bool active;
  final Color activeColor;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.count,
    required this.active,
    required this.activeColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : Colors.grey.shade600;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 21, color: color),
            const SizedBox(width: 5),
            Text('$count',
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
