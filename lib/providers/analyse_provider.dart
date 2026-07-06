// ============================================================
//  Provider d'analyse de plat
//  Envoie la photo + options au backend et recupere le bilan.
// ============================================================
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/analyse.dart';
import '../services/api_service.dart';

class AnalyseProvider extends ChangeNotifier {
  final _dio = ApiService.instance.dio;

  bool _loading = false;
  AnalyseResult? _result;
  String? _error;

  bool get loading => _loading;
  AnalyseResult? get result => _result;
  String? get error => _error;

  /// Analyse un plat a partir d'une photo locale.
  /// [imagePath] : chemin du fichier image choisi.
  Future<AnalyseResult?> analyze({
    required String imagePath,
    String? platId,
    String platName = '',
    String garniture = '',
    double portion = 1,
    String boisson = '',
    double boissonQuantite = 0,
    String note = '',
    bool consumed = false,
  }) async {
    _loading = true;
    _error = null;
    _result = null;
    notifyListeners();

    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imagePath,
          filename: 'plat_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
        'platId': ?platId,
        'platName': platName,
        'garniture': garniture,
        'portion': portion.toString(),
        'boisson': boisson,
        'boissonQuantite': boissonQuantite.toString(),
        'note': note,
        'consumed': consumed.toString(),
      });

      final res = await _dio.post('/analyses', data: formData);
      _result = AnalyseResult.fromJson(res.data);
      return _result;
    } catch (e) {
      _error = ApiService.parseError(e);
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Variante pour le web (octets en memoire au lieu d'un fichier).
  Future<AnalyseResult?> analyzeBytes({
    required List<int> bytes,
    required String filename,
    String? platId,
    String platName = '',
    String garniture = '',
    double portion = 1,
    String boisson = '',
    double boissonQuantite = 0,
    String note = '',
    bool consumed = false,
  }) async {
    _loading = true;
    _error = null;
    _result = null;
    notifyListeners();

    try {
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(bytes, filename: filename),
        'platId': ?platId,
        'platName': platName,
        'garniture': garniture,
        'portion': portion.toString(),
        'boisson': boisson,
        'boissonQuantite': boissonQuantite.toString(),
        'note': note,
        'consumed': consumed.toString(),
      });

      final res = await _dio.post('/analyses', data: formData);
      _result = AnalyseResult.fromJson(res.data);
      return _result;
    } catch (e) {
      _error = ApiService.parseError(e);
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clear() {
    _result = null;
    _error = null;
    notifyListeners();
  }
}
