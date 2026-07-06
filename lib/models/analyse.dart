// ============================================================
//  Modeles lies a l'analyse d'un plat (resultat = bilan)
// ============================================================
import 'package:flutter/material.dart';
import 'plat.dart';
import 'user.dart';

// Une barre de nutriment dans le bilan
class NutrientBar {
  final String nutrient;
  final double value;
  final double limit;
  final int percent;
  final String mode; // 'limit' ou 'mass'

  NutrientBar({
    required this.nutrient,
    required this.value,
    required this.limit,
    required this.percent,
    required this.mode,
  });

  factory NutrientBar.fromJson(Map<String, dynamic> json) => NutrientBar(
        nutrient: json['nutrient'] ?? '',
        value: (json['value'] as num?)?.toDouble() ?? 0,
        limit: (json['limit'] as num?)?.toDouble() ?? 0,
        percent: json['percent'] ?? 0,
        mode: json['mode'] ?? 'mass',
      );
}

// Resultat complet d'une analyse (le "bilan")
class AnalyseResult {
  final String? analyseId;
  final String imageUrl;
  final String detectedName;
  final List<Ingredient> ingredients;
  final double estimatedMass;
  final Map<String, dynamic> nutrition;
  final List<NutrientBar> nutrientBars;
  final double caloriesValue;
  final double caloriesBase;
  final int caloriesPercent;
  final String decision; // 'good' | 'bad'
  final String decisionReason;
  final String impact;
  final bool isMock;
  final bool isGuest;

  AnalyseResult({
    this.analyseId,
    this.imageUrl = '',
    this.detectedName = '',
    this.ingredients = const [],
    this.estimatedMass = 0,
    this.nutrition = const {},
    this.nutrientBars = const [],
    this.caloriesValue = 0,
    this.caloriesBase = 0,
    this.caloriesPercent = 0,
    this.decision = 'good',
    this.decisionReason = '',
    this.impact = '',
    this.isMock = false,
    this.isGuest = false,
  });

  bool get isGood => decision == 'good';

  factory AnalyseResult.fromJson(Map<String, dynamic> json) {
    final cal = json['calories'] ?? {};
    return AnalyseResult(
      analyseId: json['analyseId'],
      imageUrl: json['imageUrl'] ?? '',
      detectedName: json['detectedName'] ?? '',
      ingredients: (json['ingredients'] as List?)
              ?.map((e) => Ingredient.fromJson(e))
              .toList() ??
          [],
      estimatedMass: (json['estimatedMass'] as num?)?.toDouble() ?? 0,
      nutrition: Map<String, dynamic>.from(json['nutrition'] ?? {}),
      nutrientBars: (json['nutrientBars'] as List?)
              ?.map((e) => NutrientBar.fromJson(e))
              .toList() ??
          [],
      caloriesValue: (cal['value'] as num?)?.toDouble() ?? 0,
      caloriesBase: (cal['base'] as num?)?.toDouble() ?? 0,
      caloriesPercent: cal['percent'] ?? 0,
      decision: json['decision'] ?? 'good',
      decisionReason: json['decisionReason'] ?? '',
      impact: json['impact'] ?? '',
      isMock: json['isMock'] ?? false,
      isGuest: json['isGuest'] ?? false,
    );
  }
}

// Liste des nutriments suivis (memes cles que le backend)
const List<String> kNutrients = [
  'water', 'lipids', 'glucides', 'proteins', 'sodium',
  'potassium', 'fibers', 'iron', 'calcium', 'other',
];

/// Construit un AnalyseResult a partir d'une analyse sauvegardee (historique),
/// en recalculant les barres et le cercle calorique cote client.
AnalyseResult analyseResultFromSaved(Map<String, dynamic> json, AppUser? user) {
  final nutrition = Map<String, dynamic>.from(json['nutritionalValues'] ?? {});
  final ingredients = (json['ingredients'] as List?)
          ?.map((e) => Ingredient.fromJson(e))
          .toList() ??
      [];

  // Masse approximative = somme des nutriments en grammes.
  double mass = 0;
  for (final k in ['water', 'lipids', 'glucides', 'proteins', 'fibers', 'other']) {
    mass += (nutrition[k] as num?)?.toDouble() ?? 0;
  }
  if (mass <= 0) mass = 100;

  final limits = user?.dailyLimits ?? {};

  final bars = kNutrients.map((key) {
    final value = (nutrition[key] as num?)?.toDouble() ?? 0;
    final limit = (limits[key] as num?)?.toDouble() ?? 0;
    int percent;
    String mode;
    if (limit > 0) {
      percent = ((value / limit) * 100).clamp(0, 100).round();
      mode = 'limit';
    } else {
      percent = ((value / mass) * 100).clamp(0, 100).round();
      mode = 'mass';
    }
    return NutrientBar(nutrient: key, value: value, limit: limit, percent: percent, mode: mode);
  }).toList();

  final cal = (nutrition['calories'] as num?)?.toDouble() ?? 0;
  final calLimit = (limits['calories'] as num?)?.toDouble() ?? 0;
  final double calBase = calLimit > 0 ? calLimit : (mass > 0 ? mass : (cal > 0 ? cal : 1.0));
  final calPercent = ((cal / calBase) * 100).clamp(0, 100).round();

  return AnalyseResult(
    analyseId: json['_id'],
    imageUrl: json['imageUrl'] ?? '',
    detectedName: json['detectedName'] ?? '',
    ingredients: ingredients,
    estimatedMass: mass,
    nutrition: nutrition,
    nutrientBars: bars,
    caloriesValue: cal,
    caloriesBase: calBase,
    caloriesPercent: calPercent,
    decision: json['decision'] ?? 'good',
    decisionReason: '',
    impact: json['impact'] ?? '',
  );
}

// Libelles francais des nutriments
const Map<String, String> nutrientLabels = {
  'water': 'Eau',
  'lipids': 'Lipides',
  'glucides': 'Glucides',
  'proteins': 'Proteines',
  'sodium': 'Sodium',
  'potassium': 'Potassium',
  'fibers': 'Fibres',
  'iron': 'Fer',
  'calcium': 'Calcium',
  'other': 'Autre',
};

const Map<String, String> nutrientUnits = {
  'water': 'g',
  'lipids': 'g',
  'glucides': 'g',
  'proteins': 'g',
  'sodium': 'mg',
  'potassium': 'mg',
  'fibers': 'g',
  'iron': 'mg',
  'calcium': 'mg',
  'other': 'g',
};

// Couleur pertinente associee a chaque nutriment (barres de progression)
const Map<String, Color> nutrientColors = {
  'water': Color(0xFF38BDF8), // bleu clair
  'lipids': Color(0xFFEA8A2F), // ambre/orange
  'glucides': Color(0xFFFACC15), // jaune
  'proteins': Color(0xFFEF4444), // rouge
  'sodium': Color(0xFF64748B), // gris-bleu
  'potassium': Color(0xFF8B5CF6), // violet
  'fibers': Color(0xFF22C55E), // vert
  'iron': Color(0xFF92400E), // brun
  'calcium': Color(0xFF14B8A6), // turquoise
  'other': Color(0xFF9CA3AF), // gris
};

// Renvoie la couleur d'un nutriment (gris par defaut)
Color nutrientColor(String key) => nutrientColors[key] ?? const Color(0xFF9CA3AF);
