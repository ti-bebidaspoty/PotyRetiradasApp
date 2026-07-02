import 'package:dio/dio.dart';
import 'package:potyretiradasapp/data/helpers/api_helper.dart';
import 'package:potyretiradasapp/data/models/produto_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/api_service.dart';

class ProdutoService {
  final Dio _client = ApiService.dio;
  Future<ResponseModel<List<ProdutoModel>>> listarProdutos() async {
    return ApiHelper.request<List<ProdutoModel>>(
      () => _client.get('/produtos'),
      fromJson: (data) {
        final list = (data as List?) ?? [];
        return list
            .map(
              (item) =>
                  ProdutoModel.fromJson((item as Map).cast<String, dynamic>()),
            )
            .toList();
      },
    );
  }

  Future<ResponseModel<ProdutoModel>> buscarPorId(String produtoId) async {
    return ApiHelper.request<ProdutoModel>(
      () => _client.get('/produtos/$produtoId'),
      fromJson: (data) {
        return ProdutoModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<ProdutoModel>> criar(ProdutoFormModel model) async {
    return ApiHelper.request<ProdutoModel>(
      () => _client.post('/produtos', data: model.toJson(criando: true)),
      fromJson: (data) {
        return ProdutoModel.fromJson((data as Map).cast<String, dynamic>());
      },
    );
  }

  Future<ResponseModel<void>> editar(
    String produtoId,
    ProdutoFormModel model,
  ) async {
    return ApiHelper.request<void>(
      () => _client.put(
        '/produtos/$produtoId',
        data: model.toJson(criando: false),
      ),
      fromJson: (_) {},
    );
  }

  Future<ResponseModel<void>> desativar(String produtoId) async {
    return ApiHelper.request<void>(
      () => _client.delete('/produtos/$produtoId'),
      fromJson: (_) {},
    );
  }
}
