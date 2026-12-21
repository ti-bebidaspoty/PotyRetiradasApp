import 'package:potyretiradasapp/core/utils/competencia.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/colaborador_nao_retirou_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/retirada_mensal_service.dart';

class ColaboradoresSemRetiradaController extends GetxController {
  final _retiradaService = RetiradaMensalService();

  final carregando = false.obs;
  bool _buscando = false;
  final colaboradores = <ColaboradorNaoRetirouModel>[].obs;
  final termoPesquisa = ''.obs;
  final unidadeIdLogada = 0.obs;

  final anoMesController = TextEditingController();
  final pesquisaController = TextEditingController();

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
      await _carregarUnidade();
      await buscar();
    } finally {
      carregando.value = false;
    }
  }

  Future<void> _carregarUnidade() async {
    final unidade = await Prefs.getInt('unidadeId');
    unidadeIdLogada.value = unidade ?? 0;
  }

  List<ColaboradorNaoRetirouModel> get colaboradoresFiltrados {
    final termo = termoPesquisa.value.trim().toLowerCase();

    if (termo.isEmpty) {
      return colaboradores.toList();
    }

    return colaboradores.where((colaborador) {
      final nome = colaborador.colaboradorNome?.toLowerCase() ?? '';
      final unidade = colaborador.unidadeDescricao?.toLowerCase() ?? '';

      return nome.contains(termo) ||
          colaborador.colaboradorId.toLowerCase().contains(termo) ||
          unidade.contains(termo) ||
          colaborador.unidadeId.toString().contains(termo);
    }).toList();
  }

  void pesquisar(String value) {
    termoPesquisa.value = value;
  }

  void limparPesquisa() {
    pesquisaController.clear();
    termoPesquisa.value = '';
  }

  String get anoMesFormatado {
    return Competencia.formatar(anoMesController.text);
  }

  String get anoMesPorExtenso {
    return Competencia.formatar(anoMesController.text, porExtenso: true);
  }

  Future<void> buscar() async {
    if (_buscando) return;
    final anoMes = anoMesController.text.trim();

    if (!_anoMesValido(anoMes)) {
      _mostrarAviso(
        'Informe o Ano/Mês no formato AAAAMM. Exemplo: 202607.',
      );
      return;
    }

    if (unidadeIdLogada.value <= 0) {
      await _carregarUnidade();
    }

    if (unidadeIdLogada.value <= 0) {
      colaboradores.clear();
      carregando.value = false;
      _mostrarErro('Não foi possível identificar a unidade do usuário.');
      return;
    }

    carregando.value = true;
    _buscando = true;

    try {
      final result =
      await _retiradaService.listarColaboradoresQueNaoRetiraram(
        anoMes: anoMes,
        unidadeId: unidadeIdLogada.value,
      );

      if (result is Success<List<ColaboradorNaoRetirouModel>>) {
        final lista = result.data.toList();

        lista.sort(
              (a, b) => (a.colaboradorNome ?? a.colaboradorId)
              .toLowerCase()
              .compareTo(
            (b.colaboradorNome ?? b.colaboradorId).toLowerCase(),
          ),
        );

        colaboradores.value = lista;
        return;
      }

      if (result is Failure<List<ColaboradorNaoRetirouModel>>) {
        colaboradores.clear();
        _mostrarErro(result.errorMessage);
        return;
      }

      colaboradores.clear();
    } catch (e) {
      debugPrint('Erro ao buscar colaboradores sem retirada: $e');
      colaboradores.clear();
      _mostrarErro('Não foi possível consultar os colaboradores pendentes.');
    } finally {
      _buscando = false;
      carregando.value = false;
    }
  }

  bool _anoMesValido(String anoMes) {
    return Competencia.valida(anoMes);
  }

  String _anoMesAtual() {
    return Competencia.atual();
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
