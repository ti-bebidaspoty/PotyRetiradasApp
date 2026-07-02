import 'package:dio/dio.dart';
import 'package:potyretiradasapp/data/helpers/api_helper.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/tipo_model.dart';
import 'package:potyretiradasapp/data/services/api_service.dart';

class TipoService {
  final Dio _client = ApiService.dio;
  Future<ResponseModel<List<TipoModel>>> listarTipos() async {
    return ApiHelper.request<List<TipoModel>>(
      () => _client.get('/tipos'),
      fromJson: (data) {
        final list = (data as List?) ?? [];
        return list
            .map(
              (item) =>
                  TipoModel.fromJson((item as Map).cast<String, dynamic>()),
            )
            .toList();
      },
    );
  }

  Future<ResponseModel<TipoModel>> buscarPorId(String tipoId) async {
    return ApiHelper.request<TipoModel>(
      () => _client.get('/tipos/$tipoId'),
      fromJson: (data) {
        return TipoModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<TipoModel>> criar(TipoFormModel model) async {
    return ApiHelper.request<TipoModel>(
      () => _client.post('/tipos', data: model.toJson()),
      fromJson: (data) {
        return TipoModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<TipoModel>> editar(
    String tipoId,
    TipoFormModel model,
  ) async {
    return ApiHelper.request<TipoModel>(
      () => _client.put('/tipos/$tipoId', data: model.toJson()),
      fromJson: (data) {
        return TipoModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<void>> excluir(String tipoId) async {
    return ApiHelper.request<void>(
      () => _client.delete('/tipos/$tipoId'),
      fromJson: (_) {},
    );
  }
}
