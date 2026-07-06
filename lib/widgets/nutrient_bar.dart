// ============================================================
//  Barre de progression d'un nutriment (animee)
// ============================================================
import 'package:flutter/material.dart';
import '../config/theme.dart';

class NutrientBarWidget extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  final int percent;
  final String trailingText; // "20%" ou "sur 50"
  final Color? color; // couleur de la barre (selon le nutriment)

  const NutrientBarWidget({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.percent,
    required this.trailingText,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final barColor = color ?? AppTheme.barColor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                '${value.toStringAsFixed(1)} $unit  •  $trailingText',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Barre avec bords arrondis et animation de remplissage.
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                // Fond : version tres claire de la couleur du nutriment
                Container(height: 10, color: barColor.withValues(alpha: 0.15)),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: (percent.clamp(0, 100)) / 100),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) {
                    return FractionallySizedBox(
                      widthFactor: v,
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
