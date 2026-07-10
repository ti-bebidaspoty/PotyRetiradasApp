import 'package:dio/dio.dart';

import 'package:potyretiradasapp/data/models/retirada_mensal_model.dart';
import 'package:potyretiradasapp/data/services/api_service.dart';

class RetiradaMensalProdutoService {
  final Dio _client = ApiService.dio;

  Future<Map<String, dynamic>> adicionarProduto({
    required String retiradaMensalId,
    required ProdutoRetiradaRequestModel produto,
  }) async {
    final response = await _client.post(
      '/retiradas-mensais-produtos/$retiradaMensalId',
      data: produto.toJson(),
    );

    final data = response.data;

    if (data is Map<String, dynamic>) {
      return data;
    }

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception('Resposta inválida ao adicionar produto.');
  }

  Future<void> excluirProduto({
    required String retiradaMensalProdutoId,
  }) async {
    await _client.delete(
      '/retiradas-mensais-produtos/$retiradaMensalProdutoId',
    );
  }
}