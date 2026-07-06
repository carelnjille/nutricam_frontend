// ============================================================
//  Ecran "Tes Objectifs"
// ============================================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/analyse.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final Map<String, TextEditingController> _ctrl = {};
  final _calories = TextEditingController();
  final _water = TextEditingController();
  final _mass = TextEditingController();
  List<String> _intolerances = [];
  List<String> _goals = [];
  bool _saving = false;

  // 10 intolerances les plus frequentes dans le monde
  static const List<String> _intoleranceOptions = [
    'Lactose', 'Gluten', 'Arachides', 'Fruits a coque', 'Oeufs',
    'Soja', 'Poisson', 'Crustaces', 'Sesame', 'Sulfites',
  ];

  // 10 objectifs nutritionnels les plus courants
  static const List<String> _goalOptions = [
    'Perte de poids', 'Prise de masse musculaire', 'Manger equilibre',
    'Reduire le sucre', 'Reduire le sel', 'Augmenter les proteines',
    'Plus de fibres', 'Rester hydrate', 'Maintenir mon poids', 'Avoir plus d energie',
  ];

  // Nutriments en grammes/mg (hors calories/eau geres a part)
  final List<String> _nutrients = [
    'lipids', 'glucides', 'proteins', 'sodium',
    'potassium', 'fibers', 'iron', 'calcium',
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user!;
    final limits = user.dailyLimits;
    for (final n in _nutrients) {
      _ctrl[n] = TextEditingController(
          text: (limits[n] ?? 0) == 0 ? '' : '${limits[n]}');
    }
    _calories.text = (limits['calories'] ?? 0) == 0 ? '' : '${limits['calories']}';
    _water.text = (limits['water'] ?? 0) == 0 ? '' : '${limits['water']}';
    _mass.text = user.massGoal == 0 ? '' : '${user.massGoal}';
    _intolerances = List.from(user.intolerances);
    _goals = List.from(user.goals);
  }

  @override
  void dispose() {
    for (final c in _ctrl.values) {
      c.dispose();
    }
    _calories.dispose();
    _water.dispose();
    _mass.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // On capture les references avant les operations asynchrones.
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthProvider>();
    final router = GoRouter.of(context);

    setState(() => _saving = true);
    try {
      final dailyLimits = <String, dynamic>{
        'calories': double.tryParse(_calories.text) ?? 0,
        'water': double.tryParse(_water.text) ?? 0,
      };
      for (final n in _nutrients) {
        dailyLimits[n] = double.tryParse(_ctrl[n]!.text) ?? 0;
      }

      final res = await ApiService.instance.dio.put('/users/goals', data: {
        'dailyLimits': dailyLimits,
        'massGoal': double.tryParse(_mass.text) ?? 0,
        'intolerances': _intolerances,
        'goals': _goals,
      });

      await auth.setUser(res.data['user']);
      messenger.showSnackBar(
        const SnackBar(content: Text('Objectifs enregistres')),
      );
      router.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ApiService.parseError(e))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tes Objectifs')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nutriments',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _numField(_calories, 'Calories par jour (kcal)'),
            _numField(_water, 'Eau par jour (L)'),
            ..._nutrients.map((n) => _numField(
                  _ctrl[n]!,
                  '${nutrientLabels[n]} par jour (${nutrientUnits[n]})',
                )),
            _numField(_mass, 'Masse de nourriture par jour (g)'),

            const SizedBox(height: 16),
            // --- Intolerances ---
            _bubbleSection(
              title: 'Intolerances',
              options: _intoleranceOptions,
              items: _intolerances,
              onAdd: (v) => setState(() {
                if (!_intolerances.contains(v)) _intolerances.add(v);
              }),
              onRemove: (v) => setState(() => _intolerances.remove(v)),
            ),
            const SizedBox(height: 16),
            // --- Objectifs ---
            _bubbleSection(
              title: 'Objectifs',
              options: _goalOptions,
              items: _goals,
              onAdd: (v) => setState(() {
                if (!_goals.contains(v)) _goals.add(v);
              }),
              onRemove: (v) => setState(() => _goals.remove(v)),
            ),

            const SizedBox(height: 24),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Annuler'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Enregistrer'),
                ),
              ),
            ]),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _numField(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  // Section avec liste deroulante prechargee + bulles selectionnees.
  Widget _bubbleSection({
    required String title,
    required List<String> options,
    required List<String> items,
    required ValueChanged<String> onAdd,
    required ValueChanged<String> onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: null,
          isExpanded: true,
          decoration: InputDecoration(hintText: 'Choisir une option...'),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: (v) {
            if (v != null) onAdd(v);
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items
              .map((e) => Chip(
                    label: Text(e),
                    onDeleted: () => onRemove(e),
                    backgroundColor: AppTheme.barBackground,
                  ))
              .toList(),
        ),
      ],
    );
  }
}
