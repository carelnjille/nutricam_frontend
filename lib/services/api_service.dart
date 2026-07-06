// ============================================================
//  Service API : client HTTP central (Dio)
//  - ajoute automatiquement le token JWT a chaque requete
//  - transforme les erreurs serveur en messages lisibles
// ============================================================
import 'package:dio/dio.dart';
import '../config/app_config.dart';
import 'storage_service.dart';
import '../widgets/app_toast.dart';

class ApiService {
  // Singleton : une seule instance partagee dans toute l'app.
  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 60), // l'analyse IA peut etre longue
      ),
    );

    // Intercepteur : ajoute le token "Bearer" + detecte l'absence de reseau.
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await StorageService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          // Pas de connexion internet -> toast en haut de l'ecran.
          if (error.type == DioExceptionType.connectionError ||
              error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.sendTimeout ||
              error.type == DioExceptionType.receiveTimeout) {
            AppToast.offline();
          }
          handler.next(error);
        },
      ),
    );
  }

  static final ApiService instance = ApiService._internal();
  late final Dio _dio;
  Dio get dio => _dio;

  // Extrait un message d'erreur clair depuis une exception Dio.
  static String parseError(Object error) {
    if (error is DioException) {
      if (error.response?.data is Map && error.response?.data['message'] != null) {
        return error.response!.data['message'].toString();
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        return 'Impossible de joindre le serveur. Verifie que le backend est demarre.';
      }
    }
    return 'Une erreur est survenue. Reessaie.';
  }
}
