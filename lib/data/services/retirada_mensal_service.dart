import 'package:dio/dio.dart';

import 'package:potyretiradasapp/data/helpers/api_helper.dart';
import 'package:potyretiradasapp/data/models/colaborador_nao_retirou_model.dart';
import 'package:potyretiradasapp/data/models/historico_retirada_model.dart';
import 'package:potyretiradasapp/data/models/produto_configurado_mes_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/retirada_mensal_model.dart';
import 'package:potyretiradasapp/data/services/api_service.dart';

class RetiradaMensalService {
  final Dio _client = ApiService.dio;

  Future<ResponseModel<List<ProdutoConfiguradoMesModel>>>
  listarProdutosConfigurados({
    required String anoMes,
    required int unidadeId,
  }) async {
    return ApiHelper.request<List<ProdutoConfiguradoMesModel>>(
          () => _client.get(
        '/configuracoes-mensais-produtos/ano-mes/$anoMes/unidade/$unidadeId/produtos',
      ),
      fromJson: (data) {
        final list = (data as List?) ?? [];

        return list
            .map(
              (item) => ProdutoConfiguradoMesModel.fromJson(
            (item as Map).cast<String, dynamic>(),
          ),
        )
            .toList();
      },
    );
  }

  Future<ResponseModel<RetiradaMensalModel>> criar(
      CriarRetiradaMensalModel model,
      ) async {
    return ApiHelper.request<RetiradaMensalModel>(
          () => _client.post(
        '/retiradas-mensais',
        data: model.toJson(),
      ),
      fromJson: (data) {
        return RetiradaMensalModel.fromJson(
          (data as Map).cast<String, dynamic>(),
        );
      },
    );
  }

  Future<ResponseModel<List<HistoricoRetiradaModel>>> listarPorAnoMes({
    required String anoMes,
  }) async {
    return ApiHelper.request<List<HistoricoRetiradaModel>>(
          () => _client.get('/retiradas-mensais/ano-mes/$anoMes'),
      fromJson: (data) {
        final list = (data as List?) ?? [];

        return list
            .map(
              (item) => HistoricoRetiradaModel.fromJson(
            (item as Map).cast<String, dynamic>(),
          ),
        )
            .toList();
      },
    );
  }

  Future<ResponseModel<List<HistoricoRetiradaModel>>> listarPorPeriodo({
    required DateTime dataInicial,
    required DateTime dataFinal,
  }) async {
    String dataApi(DateTime data) =>
        '${data.year.toString().padLeft(4, '0')}-'
            '${data.month.toString().padLeft(2, '0')}-'
            '${data.day.toString().padLeft(2, '0')}';

    return ApiHelper.request<List<HistoricoRetiradaModel>>(
          () => _client.get(
        '/retiradas-mensais/periodo',
        queryParameters: {
          'dataInicial': dataApi(dataInicial),
          'dataFinal': dataApi(dataFinal),
        },
      ),
      fromJson: (data) => ((data as List?) ?? [])
          .map((item) => HistoricoRetiradaModel.fromJson(
        (item as Map).cast<String, dynamic>(),
      ))
          .toList(),
    );
  }

  Future<ResponseModel<HistoricoRetiradaModel>> buscarPorId(
      String retiradaMensalId,
      ) async {
    return ApiHelper.request<HistoricoRetiradaModel>(
          () => _client.get('/retiradas-mensais/$retiradaMensalId'),
      fromJson: (data) => HistoricoRetiradaModel.fromJson(
        (data as Map).cast<String, dynamic>(),
      ),
    );
  }

  Future<ResponseModel<List<ColaboradorNaoRetirouModel>>>
  listarColaboradoresQueNaoRetiraram({
    required String anoMes,
    required int unidadeId,
  }) async {
    return ApiHelper.request<List<ColaboradorNaoRetirouModel>>(
          () => _client.get(
        '/retiradas-mensais/ano-mes/$anoMes/'
            'unidade/$unidadeId/'
            'colaboradores-nao-retiraram',
      ),
      fromJson: (data) {
        final list = (data as List?) ?? [];

        return list
            .map(
              (item) => ColaboradorNaoRetirouModel.fromJson(
            (item as Map).cast<String, dynamic>(),
          ),
        )
            .toList();
      },
    );
  }
}