import 'package:dio/dio.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';

abstract class ApiHelper {
  static Future<ResponseModel<T>> request<T>(
    Future<Response> Function() request, {
    required T Function(dynamic data) fromJson,
  }) async {
    try {
      final response = await request();
      final data = fromJson(response.data);
      return Success<T>(data);
    } on DioException catch (e) {
      return Failure<T>(
        errorMessage: _getErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return Failure<T>(errorMessage: 'Erro inesperado: $e');
    }
  }

  static String _getErrorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final mensagem = data['mensagem'];
      if (mensagem != null) {
        return mensagem.toString();
      }
      final message = data['message'];
      if (message != null) {
        return message.toString();
      }
      final resposta = data['Resposta'];
      if (resposta != null) {
        return resposta.toString();
      }
    }
    if (e.response?.statusCode == 401) {
      return 'Sessão expirada ou usuário não autorizado.';
    }
    if (e.response?.statusCode == 403) {
      return 'Você não tem permissão para acessar este recurso.';
    }
    if (e.response?.statusCode == 500) {
      return 'Erro interno no servidor.';
    }
    if (e.message != null && e.message!.isNotEmpty) {
      return e.message!;
    }
    return 'Erro ao comunicar com o servidor.';
  }
}
