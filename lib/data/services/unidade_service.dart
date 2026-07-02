import 'package:dio/dio.dart';
import 'package:potyretiradasapp/data/helpers/api_helper.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/unidade_model.dart';
import 'package:potyretiradasapp/data/services/api_service.dart';

class UnidadeService {
  final Dio _client = ApiService.dio;
  Future<ResponseModel<List<UnidadeModel>>> listarUnidades() async {
    return ApiHelper.request<List<UnidadeModel>>(
      () => _client.get('/unidades'),
      fromJson: (data) {
        final list = (data as List?) ?? [];
        return list
            .map(
              (item) =>
                  UnidadeModel.fromJson((item as Map).cast<String, dynamic>()),
            )
            .toList();
      },
    );
  }

  Future<ResponseModel<UnidadeModel>> buscarPorId(int unidadeId) async {
    return ApiHelper.request<UnidadeModel>(
      () => _client.get('/unidades/$unidadeId'),
      fromJson: (data) {
        return UnidadeModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<UnidadeModel>> criar(UnidadeFormModel model) async {
    return ApiHelper.request<UnidadeModel>(
      () => _client.post('/unidades', data: model.toJson(criando: true)),
      fromJson: (data) {
        return UnidadeModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<UnidadeModel>> editar(
    int unidadeId,
    UnidadeFormModel model,
  ) async {
    return ApiHelper.request<UnidadeModel>(
      () => _client.put(
        '/unidades/$unidadeId',
        data: model.toJson(criando: false),
      ),
      fromJson: (data) {
        return UnidadeModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<void>> desativar(int unidadeId) async {
    return ApiHelper.request<void>(
      () => _client.delete('/unidades/$unidadeId'),
      fromJson: (_) {},
    );
  }
}
