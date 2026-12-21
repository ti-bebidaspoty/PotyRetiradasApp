import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';

class ApiService {
  static final Dio _dio =
      Dio(
          BaseOptions(
            //baseUrl: 'https://potyretiradasapi.bebidaspoty.com.br/api',
            baseUrl: 'https://localhost:7090/api',
            connectTimeout: const Duration(seconds: 60),
            receiveTimeout: const Duration(seconds: 60),
            sendTimeout: const Duration(seconds: 60),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              final accessToken = await Prefs.getString('accessToken');
              if (accessToken != null && accessToken.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $accessToken';
              }
              handler.next(options);
            },
            onError: (DioException e, handler) async {
              if (e.response?.statusCode == 401) {
                await Prefs.deleteAll();
                if (Get.currentRoute != AppRoutes.login) {
                  Get.offAllNamed(AppRoutes.login);
                }
              }
              handler.next(e);
            },
          ),
        );
  static Dio get dio => _dio;
}
