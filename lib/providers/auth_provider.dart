// ============================================================
//  Provider d'authentification
//  Gere l'utilisateur connecte, la connexion, l'inscription, etc.
// ============================================================
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? _user;
  bool _loading = false;
  bool _initialized = false;
  int _unreadCount = 0;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get loading => _loading;
  bool get initialized => _initialized;
  int get unreadCount => _unreadCount;

  final _dio = ApiService.instance.dio;

  // Compte les notifications non lues (pour le badge de la cloche).
  Future<void> loadUnreadCount() async {
    if (_user == null) {
      _unreadCount = 0;
      notifyListeners();
      return;
    }
    try {
      final res = await _dio.get('/users/notifications');
      final list = (res.data['notifications'] as List?) ?? [];
      _unreadCount = list.where((n) => n['read'] != true).length;
      notifyListeners();
    } catch (_) {
      // on garde la derniere valeur connue
    }
  }

  // A appeler apres ouverture de l'ecran notifications (tout devient lu).
  void clearUnread() {
    _unreadCount = 0;
    notifyListeners();
  }

  // Au demarrage : recharge l'utilisateur depuis le stockage local.
  Future<void> loadFromStorage() async {
    final stored = await StorageService.getUser();
    final token = await StorageService.getToken();
    if (stored != null && token != null) {
      _user = AppUser.fromJson(stored);
      // On rafraichit en arriere-plan (sans bloquer).
      _refreshProfile();
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> _refreshProfile() async {
    try {
      final res = await _dio.get('/auth/me');
      _user = AppUser.fromJson(res.data['user']);
      await StorageService.saveUser(_user!.toJson());
      notifyListeners();
    } catch (_) {
      // token expire ou serveur indisponible : on reste sur les donnees locales.
    }
  }

  // Connexion email / mot de passe
  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      final res = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      await _handleAuthSuccess(res.data);
    } finally {
      _setLoading(false);
    }
  }

  // Inscription. Renvoie la reponse (needsVerification, devCode...).
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    _setLoading(true);
    try {
      final res = await _dio.post('/auth/register', data: data);
      await _handleAuthSuccess(res.data);
      return Map<String, dynamic>.from(res.data);
    } finally {
      _setLoading(false);
    }
  }

  // Verifie l'email avec le code recu. Renvoie true si succes.
  Future<bool> verifyEmail(String email, String code) async {
    final res = await _dio.post('/auth/verify-email', data: {
      'email': email,
      'code': code,
    });
    if (res.data['user'] != null) {
      await _handleAuthSuccess(res.data);
    }
    return true;
  }

  // Redemande un code de verification. Renvoie le devCode en mode test (sinon null).
  Future<String?> resendCode(String email) async {
    final res = await _dio.post('/auth/resend-code', data: {'email': email});
    return res.data['devCode']?.toString();
  }

  // Connexion Google (idToken fourni par le bouton Google natif)
  Future<void> googleLogin(String idToken) async {
    _setLoading(true);
    try {
      final res = await _dio.post('/auth/google', data: {'idToken': idToken});
      await _handleAuthSuccess(res.data);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _handleAuthSuccess(Map<String, dynamic> data) async {
    await StorageService.saveToken(data['token']);
    _user = AppUser.fromJson(data['user']);
    await StorageService.saveUser(_user!.toJson());
    notifyListeners();
  }

  // Met a jour les donnees locales apres modification du profil/objectifs.
  Future<void> setUser(Map<String, dynamic> userJson) async {
    _user = AppUser.fromJson(userJson);
    await StorageService.saveUser(_user!.toJson());
    notifyListeners();
  }

  Future<void> logout() async {
    await StorageService.clear();
    _user = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}
