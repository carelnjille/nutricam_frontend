// ============================================================
//  Ecran Bilan de l'analyse
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/theme.dart';
import '../models/analyse.dart';
import '../widgets/nutrient_bar.dart';
import '../widgets/stat_circle.dart';

class BilanScreen extends StatelessWidget {
  final AnalyseResult result;
  const BilanScreen({super.key, required this.result});

  // Construit une phrase fluide listant les ingredients et leurs quantites.
  // Ex : "Ce plat contient 170 g de feuilles de ndole, 60 g de pate d'arachide..."
  String _compositionSentence(AnalyseResult r) {
    if (r.ingredients.isEmpty) {
      return 'La composition detaillee de ce plat n\'est pas disponible.';
    }
    final parts = r.ingredients
        .map((ing) => '${ing.quantity.toStringAsFixed(0)} ${ing.unit} de ${ing.name}')
        .toList();
    String corps;
    if (parts.length == 1) {
      corps = parts.first;
    } else {
      corps = '${parts.sublist(0, parts.length - 1).join(', ')} et ${parts.last}';
    }
    return 'Ce plat contient $corps.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilan de l\'Analyse'),
        leading: BackButton(
            onPressed: () => context.canPop() ? context.pop() : context.go('/home')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Image + nom detecte ---
            if (result.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  result.imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              result.detectedName.isNotEmpty ? result.detectedName : 'Plat analyse',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // --- Composition (une seule phrase fluide) ---
            _SectionTitle('Composition'),
            Text(
              _compositionSentence(result),
              style: const TextStyle(height: 1.5),
            ),
            const SizedBox(height: 20),

            // --- Nutriments ---
            _SectionTitle('Nutriments'),
            ...result.nutrientBars.map((bar) {
              final label = nutrientLabels[bar.nutrient] ?? bar.nutrient;
              final unit = nutrientUnits[bar.nutrient] ?? 'g';
              final trailing = bar.mode == 'limit'
                  ? 'sur ${bar.limit.toStringAsFixed(0)}'
                  : '${bar.percent}%';
              return NutrientBarWidget(
                label: label,
                value: bar.value,
                unit: unit,
                percent: bar.percent,
                trailingText: trailing,
                color: nutrientColor(bar.nutrient),
              );
            }),
            const SizedBox(height: 24),

            // --- Apport en calories ---
            _SectionTitle('Apport en calories'),
            const SizedBox(height: 8),
            Center(
              child: StatCircle(
                percent: result.caloriesPercent.toDouble(),
                centerValue: '${result.caloriesValue.toInt()}',
                centerLabel: 'kcal sur ${result.caloriesBase.toInt()}',
              ),
            ),
            const SizedBox(height: 24),

            // --- Impact ---
            _SectionTitle('Impact'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.barBackground.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(result.impact),
            ),
            const SizedBox(height: 24),

            // --- Decision : petit rond colore + texte ---
            _SectionTitle('Decision'),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: result.isGood ? AppTheme.good : AppTheme.bad,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  result.isGood ? 'A consommer' : 'A ne pas consommer',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: result.isGood ? AppTheme.good : AppTheme.bad,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Terminer'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryDark,
        ),
      ),
    );
  }
}
