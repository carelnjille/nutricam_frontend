// ============================================================
//  Ecran Analyse (bouton + central)
// ============================================================
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/plat_provider.dart';
import '../providers/analyse_provider.dart';
import '../models/plat.dart';

class AnalyseScreen extends StatefulWidget {
  const AnalyseScreen({super.key});

  @override
  State<AnalyseScreen> createState() => _AnalyseScreenState();
}

class _AnalyseScreenState extends State<AnalyseScreen> {
  final _picker = ImagePicker();
  XFile? _image;
  Uint8List? _imageBytes;

  Plat? _selectedPlat;
  String? _garniture;
  double _portion = 1;
  String? _boisson;
  double _boissonQuantite = 250; // ml
  final _note = TextEditingController();
  bool _consumed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<PlatProvider>();
      if (p.plats.isEmpty) p.loadPlats();
      p.loadSettings(); // garnitures et boissons globales
    });
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _image = picked;
        _imageBytes = bytes;
      });
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choisir depuis la galerie'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _analyze() async {
    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisis ou prends d\'abord une photo du plat.')),
      );
      return;
    }
    final analyse = context.read<AnalyseProvider>();
    final result = await analyse.analyzeBytes(
      bytes: _imageBytes!,
      filename: _image?.name ?? 'plat.jpg',
      platId: _selectedPlat?.id,
      platName: _selectedPlat?.name ?? '',
      garniture: _garniture ?? '',
      portion: _portion,
      boisson: _boisson ?? '',
      boissonQuantite: _boisson != null ? _boissonQuantite : 0,
      note: _note.text,
      consumed: _consumed,
    );

    if (!mounted) return;
    if (result != null) {
      context.push('/bilan', extra: result);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(analyse.error ?? 'Echec de l\'analyse.'),
          backgroundColor: AppTheme.bad,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final platProvider = context.watch<PlatProvider>();
    final analyse = context.watch<AnalyseProvider>();
    final prenom = auth.user?.firstName;

    // Garnitures : celles du plat choisi en priorite, sinon la liste globale (admin).
    final garnitures = _selectedPlat?.garnitures.isNotEmpty == true
        ? _selectedPlat!.garnitures
        : (platProvider.garnitures.isNotEmpty
            ? platProvider.garnitures
            : ['Riz blanc', 'Plantain', 'Frites', 'Manioc', 'Aucune']);
    // Boissons : liste globale geree par l'admin (avec repli).
    final boissons = platProvider.boissons.isNotEmpty
        ? platProvider.boissons
        : ['Eau', 'Jus naturel', 'Soda', 'Bissap'];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                prenom != null ? 'Salut $prenom !!' : 'Salut !!',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Text('On analyse quoi aujourd\'hui ?',
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),

              // --- Plat + bouton photo ---
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<Plat>(
                      initialValue: _selectedPlat,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Votre Plat'),
                      hint: const Text('Choisir un plat'),
                      items: platProvider.plats
                          .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                          .toList(),
                      onChanged: (v) => setState(() {
                        _selectedPlat = v;
                        _garniture = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.photo_camera, color: Colors.white),
                      onPressed: _showImageOptions,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- Apercu photo (squelette si vide) ---
              GestureDetector(
                onTap: _showImageOptions,
                child: _imageBytes == null ? _skeleton() : _preview(),
              ),
              const SizedBox(height: 16),

              // --- Garniture ---
              DropdownButtonFormField<String>(
                initialValue: _garniture,
                decoration: const InputDecoration(labelText: 'Garniture'),
                items: garnitures
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _garniture = v),
              ),
              const SizedBox(height: 12),

              // --- Portion ---
              DropdownButtonFormField<double>(
                initialValue: _portion,
                decoration: const InputDecoration(labelText: 'Portion'),
                items: List.generate(19, (i) => 1 + i * 0.5)
                    .map((p) => DropdownMenuItem(value: p, child: Text('$p')))
                    .toList(),
                onChanged: (v) => setState(() => _portion = v ?? 1),
              ),
              const SizedBox(height: 12),

              // --- Boisson + quantite ---
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue: _boisson,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Boisson'),
                      items: boissons
                          .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                          .toList(),
                      onChanged: (v) => setState(() => _boisson = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<double>(
                      initialValue: _boissonQuantite,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Quantite'),
                      items: const [125.0, 200.0, 250.0, 330.0, 500.0, 750.0, 1000.0]
                          .map((q) => DropdownMenuItem(
                              value: q, child: Text('${q.toInt()} ml')))
                          .toList(),
                      onChanged: _boisson == null
                          ? null
                          : (v) => setState(() => _boissonQuantite = v ?? 250),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // --- Note ---
              TextField(
                controller: _note,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  hintText: 'Une remarque sur ce plat...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),

              // --- Case a cocher ---
              CheckboxListTile(
                value: _consumed,
                onChanged: (v) => setState(() => _consumed = v ?? false),
                title: const Text('Je vais consommer ce plat'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 8),

              // --- Bouton Analyser ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: analyse.loading ? null : _analyze,
                  icon: analyse.loading
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.auto_awesome),
                  label: Text(analyse.loading ? 'Analyse en cours...' : 'Analyser'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Cadre en pointilles avec effet de chargement (squelette)
  Widget _skeleton() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.barBackground.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.accent,
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_outlined, size: 40, color: AppTheme.accent),
          SizedBox(height: 8),
          Text('Touche pour ajouter une photo',
              style: TextStyle(color: AppTheme.accent)),
        ],
      ),
    );
  }

  Widget _preview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.memory(
        _imageBytes!,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }
}
