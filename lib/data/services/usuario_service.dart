import 'package:dio/dio.dart';
import 'package:potyretiradasapp/data/helpers/api_helper.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/usuario_model.dart';
import 'package:potyretiradasapp/data/services/api_service.dart';

class UsuarioService {
  final Dio _client = ApiService.dio;
  Future<ResponseModel<List<UsuarioModel>>> listarUsuarios() async {
    return ApiHelper.request<List<UsuarioModel>>(
      () => _client.get('/usuarios'),
      fromJson: (data) {
        final list = (data as List?) ?? [];
        return list
            .map(
              (item) =>
                  UsuarioModel.fromJson((item as Map).cast<String, dynamic>()),
            )
            .toList();
      },
    );
  }

  Future<ResponseModel<UsuarioModel>> buscarPorId(String usuarioId) async {
    return ApiHelper.request<UsuarioModel>(
      () => _client.get('/usuarios/$usuarioId'),
      fromJson: (data) {
        return UsuarioModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<UsuarioModel>> criar(UsuarioFormModel model) async {
    return ApiHelper.request<UsuarioModel>(
      () => _client.post('/usuarios', data: model.toJson(criando: true)),
      fromJson: (data) {
        return UsuarioModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<UsuarioModel>> editar(
    String usuarioId,
    UsuarioFormModel model,
  ) async {
    return ApiHelper.request<UsuarioModel>(
      () => _client.put(
        '/usuarios/$usuarioId',
        data: model.toJson(criando: false),
      ),
      fromJson: (data) {
        return UsuarioModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<void>> desativar(String usuarioId) async {
    return ApiHelper.request<void>(
      () => _client.delete('/usuarios/$usuarioId'),
      fromJson: (_) {},
    );
  }
}
