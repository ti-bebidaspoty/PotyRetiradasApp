import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/historico_retirada_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/retirada_mensal_service.dart';

class HistoricoRetiradasController extends GetxController {
  final _retiradaService = RetiradaMensalService();

  final carregando = false.obs;

  final anoMesController = TextEditingController();
  final pesquisaController = TextEditingController();

  final retiradas = <HistoricoRetiradaModel>[].obs;
  final termoPesquisa = ''.obs;

  final administradorLogado = false.obs;
  final unidadeIdLogada = 0.obs;

  @override
  void onInit() {
    super.onInit();
    anoMesController.text = _anoMesAtual();
    carregarDadosIniciais();
  }

  @override
  void onClose() {
    anoMesController.dispose();
    pesquisaController.dispose();
    super.onClose();
  }

  Future<void> carregarDadosIniciais() async {
    carregando.value = true;

    try {
      await carregarPermissao();
      await buscar();
    } finally {
      carregando.value = false;
    }
  }

  Future<void> carregarPermissao() async {
    final admin = await Prefs.getBool('administrador');
    final unidade = await Prefs.getInt('unidadeId');

    administradorLogado.value = admin ?? false;
    unidadeIdLogada.value = unidade ?? 0;
  }

  List<HistoricoRetiradaModel> get retiradasFiltradas {
    final termo = termoPesquisa.value.trim().toLowerCase();

    var lista = retiradas.toList();

    if (!administradorLogado.value && unidadeIdLogada.value > 0) {
      lista = lista
          .where((retirada) => retirada.unidadeId == unidadeIdLogada.value)
          .toList();
    }

    if (termo.isEmpty) {
      return lista;
    }

    return lista.where((retirada) {
      final colaborador = retirada.colaboradorNome?.toLowerCase() ?? '';
      final operador = retirada.operador.toLowerCase();
      final retiradoPor = retirada.retiradoPor?.toLowerCase() ?? '';
      final unidade = retirada.unidadeDescricao?.toLowerCase() ?? '';

      final encontrouProduto = retirada.produtos.any((produto) {
        final descricao = produto.produtoDescricao?.toLowerCase() ?? '';

        return produto.produtoId.toLowerCase().contains(termo) ||
            descricao.contains(termo);
      });

      return colaborador.contains(termo) ||
          operador.contains(termo) ||
          retiradoPor.contains(termo) ||
          unidade.contains(termo) ||
          retirada.unidadeId.toString().contains(termo) ||
          encontrouProduto;
    }).toList();
  }

  List<ProdutoResumoHistoricoModel> get resumoProdutos {
    final acumulado = <String, ProdutoResumoHistoricoModel>{};

    for (final retirada in retiradasFiltradas) {
      for (final produto in retirada.produtos) {
        final existente = acumulado[produto.produtoId];

        if (existente == null) {
          acumulado[produto.produtoId] = ProdutoResumoHistoricoModel(
            produtoId: produto.produtoId,
            produtoDescricao: produto.produtoDescricao,
            quantidadeTotal: produto.quantidade,
          );
        } else {
          acumulado[produto.produtoId] = existente.copyWith(
            quantidadeTotal: existente.quantidadeTotal + produto.quantidade,
          );
        }
      }
    }

    final lista = acumulado.values.toList();

    lista.sort(
          (a, b) => (a.produtoDescricao ?? a.produtoId)
          .compareTo(b.produtoDescricao ?? b.produtoId),
    );

    return lista;
  }

  int get quantidadeTotalMes {
    return resumoProdutos.fold<int>(
      0,
          (total, produto) => total + produto.quantidadeTotal,
    );
  }

  void pesquisar(String value) {
    termoPesquisa.value = value;
  }

  void limparPesquisa() {
    pesquisaController.clear();
    termoPesquisa.value = '';
  }

  Future<void> buscar() async {
    final anoMes = anoMesController.text.trim();

    if (!_anoMesValido(anoMes)) {
      _mostrarAviso('Informe o Ano/Mês no formato AAAAMM. Exemplo: 202606.');
      return;
    }

    carregando.value = true;

    try {
      final result = await _retiradaService.listarPorAnoMes(
        anoMes: anoMes,
      );

      if (result is Success<List<HistoricoRetiradaModel>>) {
        retiradas.value = result.data;
        return;
      }

      if (result is Failure<List<HistoricoRetiradaModel>>) {
        retiradas.clear();
        _mostrarErro(result.errorMessage);
        return;
      }

      retiradas.clear();
    } catch (e) {
      retiradas.clear();
      _mostrarErro('Erro inesperado ao buscar histórico.');
    } finally {
      carregando.value = false;
    }
  }

  String formatarData(DateTime? data) {
    if (data == null) {
      return '-';
    }

    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final ano = data.year.toString();
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$ano $hora:$minuto';
  }

  String get anoMesFormatado {
    final anoMes = anoMesController.text.trim();

    if (anoMes.length != 6) {
      return anoMes;
    }

    final ano = anoMes.substring(0, 4);
    final mes = anoMes.substring(4, 6);

    return '$mes/$ano';
  }

  String _anoMesAtual() {
    final agora = DateTime.now();
    final mes = agora.month.toString().padLeft(2, '0');

    return '${agora.year}$mes';
  }

  bool _anoMesValido(String anoMes) {
    if (anoMes.length != 6) {
      return false;
    }

    final ano = int.tryParse(anoMes.substring(0, 4));
    final mes = int.tryParse(anoMes.substring(4, 6));

    if (ano == null || mes == null) {
      return false;
    }

    return ano >= 2000 && ano <= 2100 && mes >= 1 && mes <= 12;
  }

  void _mostrarAviso(String mensagem) {
    Get.snackbar(
      'Atenção',
      mensagem,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange.shade100,
      colorText: Colors.orange.shade900,
    );
  }

  void _mostrarErro(String mensagem) {
    Get.snackbar(
      'Erro',
      mensagem,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
    );
  }
}