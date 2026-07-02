import 'package:dio/dio.dart';
import 'package:potyretiradasapp/data/helpers/api_helper.dart';
import 'package:potyretiradasapp/data/models/colaborador_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/api_service.dart';

class ColaboradorService {
  final Dio _client = ApiService.dio;
  Future<ResponseModel<List<ColaboradorModel>>> listarColaboradores() async {
    return ApiHelper.request<List<ColaboradorModel>>(
      () => _client.get('/colaboradores'),
      fromJson: (data) {
        final list = (data as List?) ?? [];
        return list
            .map(
              (item) => ColaboradorModel.fromJson(
                (item as Map).cast<String, dynamic>(),
              ),
            )
            .toList();
      },
    );
  }

  Future<ResponseModel<ColaboradorModel>> buscarPorId(
    String colaboradorId,
  ) async {
    return ApiHelper.request<ColaboradorModel>(
      () => _client.get('/colaboradores/$colaboradorId'),
      fromJson: (data) {
        return ColaboradorModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<ColaboradorModel>> criar(
    ColaboradorFormModel model,
  ) async {
    return ApiHelper.request<ColaboradorModel>(
      () => _client.post('/colaboradores', data: model.toJson()),
      fromJson: (data) {
        return ColaboradorModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<ColaboradorModel>> editar(
    String colaboradorId,
    ColaboradorFormModel model,
  ) async {
    return ApiHelper.request<ColaboradorModel>(
      () => _client.put('/colaboradores/$colaboradorId', data: model.toJson()),
      fromJson: (data) {
        return ColaboradorModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<void>> desativar(String colaboradorId) async {
    return ApiHelper.request<void>(
      () => _client.delete('/colaboradores/$colaboradorId'),
      fromJson: (_) {},
    );
  }
}
