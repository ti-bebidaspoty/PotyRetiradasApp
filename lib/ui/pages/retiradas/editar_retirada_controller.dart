import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/colaborador_model.dart';
import 'package:potyretiradasapp/data/models/historico_retirada_model.dart';
import 'package:potyretiradasapp/data/models/produto_configurado_mes_model.dart';
import 'package:potyretiradasapp/data/models/retirada_mensal_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/tipo_model.dart';
import 'package:potyretiradasapp/data/services/colaborador_service.dart';
import 'package:potyretiradasapp/data/services/retirada_mensal_produto_sevice.dart';
import 'package:potyretiradasapp/data/services/retirada_mensal_service.dart';
import 'package:potyretiradasapp/data/services/tipo_service.dart';

class EditarRetiradaController extends GetxController {
  final _retiradaMensalService = RetiradaMensalService();
  final _produtoService = RetiradaMensalProdutoService();
  final _colaboradorService = ColaboradorService();
  final _tipoService = TipoService();

  late HistoricoRetiradaModel retirada;

  final carregando = false.obs;
  final processando = false.obs;
  final retiradaDisponivel = false.obs;

  final produtosRetirada = <ProdutoHistoricoRetiradaModel>[].obs;
  final produtosConfigurados = <ProdutoConfiguradoMesModel>[].obs;

  final tipoColaborador = Rxn<TipoModel>();

  final pesquisaProdutoController = TextEditingController();
  final termoPesquisaProduto = ''.obs;

  // Quantidade total de pacotes já registrados na retirada.
  int get quantidadeTotalAtual {
    return produtosRetirada.fold(0, (total, p) => total + p.quantidade);
  }

  // Quantidade restante que o colaborador ainda pode retirar.
  int get limiteRestante {
    final tipo = tipoColaborador.value;
    if (tipo == null || tipo.quantidadeRetirada <= 0) return 0;
    final restante = tipo.quantidadeRetirada - quantidadeTotalAtual;
    return restante < 0 ? 0 : restante;
  }

  @override
  void onInit() {
    super.onInit();

    final retiradaMensalId =
        Get.parameters['retiradaMensalId'] ?? '';
    final args = Get.arguments;

    if (args is HistoricoRetiradaModel &&
        args.retiradaMensalId == retiradaMensalId) {
      // Caminho rápido: navegação normal, usa o objeto recebido.
      _inicializarComRetirada(args);
    } else if (retiradaMensalId.isNotEmpty) {
      // Reload ou acesso direto à URL: busca os dados na API pelo ID.
      carregarRetiradaPorId(retiradaMensalId);
    }
    // Se nem args nem ID estiverem disponíveis,
    // retiradaDisponivel fica false e a página exibe _SemDadosState.
  }

  @override
  void onClose() {
    pesquisaProdutoController.dispose();
    super.onClose();
  }

  /// Inicializa o estado a partir de um objeto já disponível.
  void _inicializarComRetirada(HistoricoRetiradaModel r) {
    retirada = r;
    produtosRetirada.value =
        List<ProdutoHistoricoRetiradaModel>.from(r.produtos);
    retiradaDisponivel.value = true;
    Future.wait([
      carregarProdutosConfigurados(),
      carregarTipoColaborador(),
    ]);
  }

  /// Busca a retirada na API pelo ID (usado em reload / acesso direto à URL).
  Future<void> carregarRetiradaPorId(String retiradaMensalId) async {
    carregando.value = true;
    try {
      final result =
          await _retiradaMensalService.buscarPorId(retiradaMensalId);

      if (result is Success<HistoricoRetiradaModel>) {
        retirada = result.data;
        produtosRetirada.value =
            List<ProdutoHistoricoRetiradaModel>.from(result.data.produtos);
        retiradaDisponivel.value = true;
        await Future.wait([
          carregarProdutosConfigurados(),
          carregarTipoColaborador(),
        ]);
        return;
      }

      if (result is Failure<HistoricoRetiradaModel>) {
        _mostrarErro(result.errorMessage);
      }
    } finally {
      carregando.value = false;
    }
  }

  Future<void> carregarProdutosConfigurados() async {
    if (!retiradaDisponivel.value) return;
    carregando.value = true;
    try {
      final result = await _retiradaMensalService.listarProdutosConfigurados(
        anoMes: retirada.anoMes,
        unidadeId: retirada.unidadeId,
      );

      if (result is Success<List<ProdutoConfiguradoMesModel>>) {
        produtosConfigurados.value = result.data;
      }

      if (result is Failure<List<ProdutoConfiguradoMesModel>>) {
        _mostrarErro(result.errorMessage);
      }
    } finally {
      carregando.value = false;
    }
  }

  Future<void> carregarTipoColaborador() async {
    if (!retiradaDisponivel.value) return;
    final colaboradorId = retirada.colaboradorId;
    if (colaboradorId.isEmpty) return;

    try {
      // Carrega o colaborador para obter o tipoId
      final colaboradorResult =
          await _colaboradorService.buscarPorId(colaboradorId);

      if (colaboradorResult is! Success<ColaboradorModel>) return;

      final colaborador = (colaboradorResult as Success<ColaboradorModel>).data;
      final tipoId = colaborador.tipoId;

      if (tipoId.isEmpty) return;

      // Carrega os tipos e localiza o correto
      final tiposResult = await _tipoService.listarTipos();

      if (tiposResult is! Success<List<TipoModel>>) return;

      final tipos = (tiposResult as Success<List<TipoModel>>).data;
      tipoColaborador.value = tipos.where((t) => t.tipoId == tipoId).firstOrNull;
    } catch (_) {
      // Falha silenciosa: a validação de tipo será ignorada
    }
  }

  List<ProdutoConfiguradoMesModel> get produtosConfiguradosFiltrados {
    final termo = termoPesquisaProduto.value.trim().toLowerCase();
    if (termo.isEmpty) return produtosConfigurados.toList();
    return produtosConfigurados
        .where((p) => p.produtoDescricao.toLowerCase().contains(termo))
        .toList();
  }

  void pesquisarProdutos(String value) {
    termoPesquisaProduto.value = value;
  }

  void limparPesquisa() {
    pesquisaProdutoController.clear();
    termoPesquisaProduto.value = '';
  }

  Future<void> excluirProduto(ProdutoHistoricoRetiradaModel produto) async {
    final confirmou = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Remover produto'),
        content: Text(
          'Deseja remover "${produto.produtoDescricao ?? produto.produtoId}" desta retirada?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              'Remover',
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );

    if (confirmou != true) return;

    processando.value = true;
    try {
      await _produtoService.excluirProduto(
        retiradaMensalProdutoId: produto.retiradaMensalProdutoId,
      );

      produtosRetirada.remove(produto);

      Get.snackbar(
        'Sucesso',
        'Produto removido com sucesso.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
        margin: const EdgeInsets.all(16),
      );
    } catch (_) {
      _mostrarErro('Erro ao remover produto. Tente novamente.');
    } finally {
      processando.value = false;
    }
  }

  Future<void> adicionarProduto(
    ProdutoConfiguradoMesModel produto,
    int quantidade,
  ) async {
    if (quantidade <= 0) {
      _mostrarAviso('Informe uma quantidade válida.');
      return;
    }

    if (quantidade > produto.maximo) {
      _mostrarAviso(
        'Quantidade máxima para ${produto.produtoDescricao}: ${produto.maximo}.',
      );
      return;
    }

    // Valida o limite do tipo do colaborador
    final tipo = tipoColaborador.value;
    if (tipo != null && tipo.quantidadeRetirada > 0) {
      final totalAposAdicao = quantidadeTotalAtual + quantidade;
      if (totalAposAdicao > tipo.quantidadeRetirada) {
        _mostrarAviso(
          'Este colaborador pode retirar no máximo ${tipo.quantidadeRetirada} item(ns), conforme o tipo ${tipo.descricao}.',
        );
        return;
      }
    }

    processando.value = true;
    try {
      final model = ProdutoRetiradaRequestModel(
        produtoId: produto.produtoId,
        quantidade: quantidade,
      );

      final resposta = await _produtoService.adicionarProduto(
        retiradaMensalId: retirada.retiradaMensalId,
        produto: model,
      );

      final novoId =
          resposta['retiradaMensalProdutoId']?.toString() ?? '';

      produtosRetirada.add(
        ProdutoHistoricoRetiradaModel(
          retiradaMensalProdutoId: novoId,
          produtoId: produto.produtoId,
          produtoDescricao: produto.produtoDescricao,
          quantidade: quantidade,
        ),
      );

      Get.snackbar(
        'Sucesso',
        'Produto adicionado com sucesso.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
        margin: const EdgeInsets.all(16),
      );
    } catch (_) {
      _mostrarErro('Erro ao adicionar produto. Tente novamente.');
    } finally {
      processando.value = false;
    }
  }

  void _mostrarAviso(String mensagem) {
    Get.snackbar(
      'Atenção',
      mensagem,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange.shade100,
      colorText: Colors.orange.shade900,
      margin: const EdgeInsets.all(16),
    );
  }

  void _mostrarErro(String mensagem) {
    Get.snackbar(
      'Erro',
      mensagem,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
      margin: const EdgeInsets.all(16),
    );
  }
}
