import 'package:dio/dio.dart';
import 'package:potyretiradasapp/data/helpers/api_helper.dart';
import 'package:potyretiradasapp/data/models/configuracao_mensal_produto_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/api_service.dart';

class ConfiguracaoMensalProdutoService {
  final Dio _client = ApiService.dio;
  Future<ResponseModel<List<ConfiguracaoMensalProdutoModel>>> listar() async {
    return ApiHelper.request<List<ConfiguracaoMensalProdutoModel>>(
      () => _client.get('/configuracoes-mensais-produtos'),
      fromJson: (data) {
        final list = (data as List?) ?? [];
        return list
            .map(
              (item) => ConfiguracaoMensalProdutoModel.fromJson(
                (item as Map).cast<String, dynamic>(),
              ),
            )
            .toList();
      },
    );
  }

  Future<ResponseModel<ConfiguracaoMensalProdutoModel>> buscarPorId(
    String configuracaoMensalId,
  ) async {
    return ApiHelper.request<ConfiguracaoMensalProdutoModel>(
      () =>
          _client.get('/configuracoes-mensais-produtos/$configuracaoMensalId'),
      fromJson: (data) {
        return ConfiguracaoMensalProdutoModel.fromJson(
          (data as Map).cast<String, dynamic>(),
        );
      },
    );
  }

  Future<ResponseModel<ConfiguracaoMensalProdutoModel>> criar(
    ConfiguracaoMensalProdutoFormModel model,
  ) async {
    return ApiHelper.request<ConfiguracaoMensalProdutoModel>(
      () =>
          _client.post('/configuracoes-mensais-produtos', data: model.toJson()),
      fromJson: (data) {
        return ConfiguracaoMensalProdutoModel.fromJson(
          (data as Map).cast<String, dynamic>(),
        );
      },
    );
  }

  Future<ResponseModel<ConfiguracaoMensalProdutoModel>> editar(
    String configuracaoMensalId,
    ConfiguracaoMensalProdutoFormModel model,
  ) async {
    return ApiHelper.request<ConfiguracaoMensalProdutoModel>(
      () => _client.put(
        '/configuracoes-mensais-produtos/$configuracaoMensalId',
        data: model.toJson(),
      ),
      fromJson: (data) {
        return ConfiguracaoMensalProdutoModel.fromJson(
          (data as Map).cast<String, dynamic>(),
        );
      },
    );
  }

  Future<ResponseModel<void>> excluir(String configuracaoMensalId) async {
    return ApiHelper.request<void>(
      () => _client.delete(
        '/configuracoes-mensais-produtos/$configuracaoMensalId',
      ),
      fromJson: (_) {},
    );
  }
}
