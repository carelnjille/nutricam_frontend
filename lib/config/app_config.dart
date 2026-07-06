// ============================================================
//  Configuration globale de l'application CalSanta
// ============================================================

class AppConfig {
  // Adresse de base de l'API backend.
  //
  // IMPORTANT selon l'appareil utilise pour tester :
  //  - Navigateur (Chrome) ou Windows/Desktop : http://localhost:5000/api
  //  - Emulateur Android : http://10.0.2.2:5000/api
  //  - Telephone physique : http://<IP_DE_TON_PC>:5000/api (ex: 192.168.1.10)
   static const String apiBaseUrl = 'https://calsanta-backend.onrender.com/api';

  static const String appName = 'CalSanta';

  // Cles utilisees pour le stockage local (SharedPreferences)
  static const String tokenKey = 'calsanta_token';
  static const String userKey = 'calsanta_user';
  static const String themeKey = 'calsanta_theme';
}
