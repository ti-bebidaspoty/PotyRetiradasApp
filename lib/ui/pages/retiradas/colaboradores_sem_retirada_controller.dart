import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/colaborador_nao_retirou_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/retirada_mensal_service.dart';

class ColaboradoresSemRetiradaController extends GetxController {
  final _retiradaService = RetiradaMensalService();

  final carregando = false.obs;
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
    final anoMes = anoMesController.text.trim();

    if (anoMes.length != 6) return anoMes;

    final ano = anoMes.substring(0, 4);
    final mes = anoMes.substring(4, 6);

    return '$mes/$ano';
  }

  String get anoMesPorExtenso {
    final anoMes = anoMesController.text.trim();

    if (anoMes.length != 6) return anoMes;

    final ano = anoMes.substring(0, 4);
    final mes = anoMes.substring(4, 6);

    const meses = {
      '01': 'Janeiro',
      '02': 'Fevereiro',
      '03': 'Março',
      '04': 'Abril',
      '05': 'Maio',
      '06': 'Junho',
      '07': 'Julho',
      '08': 'Agosto',
      '09': 'Setembro',
      '10': 'Outubro',
      '11': 'Novembro',
      '12': 'Dezembro',
    };

    final mesNome = meses[mes] ?? mes;
    return '$mesNome / $ano';
  }

  Future<void> buscar() async {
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
      carregando.value = false;
    }
  }

  bool _anoMesValido(String anoMes) {
    if (anoMes.length != 6) return false;

    final ano = int.tryParse(anoMes.substring(0, 4));
    final mes = int.tryParse(anoMes.substring(4, 6));

    if (ano == null || mes == null) return false;

    return ano >= 2000 && ano <= 2100 && mes >= 1 && mes <= 12;
  }

  String _anoMesAtual() {
    final agora = DateTime.now();
    final mes = agora.month.toString().padLeft(2, '0');
    return '${agora.year}$mes';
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
