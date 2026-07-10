import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/unidade_model.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/unidade_service.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';

class UnidadesController extends GetxController {
  final _unidadeService = UnidadeService();

  final unidades = <UnidadeModel>[].obs;
  final carregando = false.obs;
  final salvando = false.obs;
  final administradorLogado = false.obs;

  final unidadeSelecionada = Rxn<UnidadeModel>();
  final somenteVisualizacao = true.obs;

  final pesquisaController = TextEditingController();
  final unidadeIdController = TextEditingController();
  final descricaoController = TextEditingController();

  final unidadeAtiva = true.obs;
  final termoPesquisa = ''.obs;

  List<UnidadeModel> get unidadesFiltradas {
    final termo = termoPesquisa.value.trim().toLowerCase();

    if (termo.isEmpty) {
      return unidades;
    }

    return unidades.where((unidade) {
      final statusTexto = unidade.status ? 'ativo' : 'inativo';

      return unidade.unidadeId.toString().contains(termo) ||
          unidade.descricao.toLowerCase().contains(termo) ||
          statusTexto.contains(termo);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    carregarDadosIniciais();
  }

  Future<void> carregarDadosIniciais() async {
    await carregarPermissao();
    await listar();
  }

  @override
  void onClose() {
    pesquisaController.dispose();
    unidadeIdController.dispose();
    descricaoController.dispose();
    super.onClose();
  }

  Future<void> carregarPermissao() async {
    final admin = await Prefs.getBool('administrador');
    administradorLogado.value = admin ?? false;
  }

  Future<void> listar() async {
    carregando.value = true;

    try {
      final result = await _unidadeService.listarUnidades();

      if (result is Success<List<UnidadeModel>>) {
        unidades.value = result.data;
        return;
      }

      if (result is Failure<List<UnidadeModel>>) {
        Get.snackbar(
          'Erro',
          result.errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );
      }
    } finally {
      carregando.value = false;
    }
  }

  void pesquisar(String value) {
    termoPesquisa.value = value;
  }

  void limparPesquisa() {
    pesquisaController.clear();
    termoPesquisa.value = '';
  }

  void novo() {
    if (!administradorLogado.value) {
      return;
    }

    unidadeSelecionada.value = null;
    somenteVisualizacao.value = false;

    unidadeIdController.clear();
    descricaoController.clear();
    unidadeAtiva.value = true;

    Get.toNamed(AppRoutes.unidadeForm);
  }

  void abrirDetalhes(UnidadeModel unidade) {
    unidadeSelecionada.value = unidade;
    somenteVisualizacao.value = !administradorLogado.value;

    preencherFormulario(unidade);

    Get.toNamed(AppRoutes.unidadeForm);
  }

  void editar(UnidadeModel unidade) {
    if (!administradorLogado.value) {
      return;
    }

    unidadeSelecionada.value = unidade;
    somenteVisualizacao.value = false;

    preencherFormulario(unidade);

    Get.toNamed(AppRoutes.unidadeForm);
  }

  void preencherFormulario(UnidadeModel unidade) {
    unidadeIdController.text = unidade.unidadeId.toString();
    descricaoController.text = unidade.descricao;
    unidadeAtiva.value = unidade.status;
  }

  Future<void> salvar() async {
    if (!administradorLogado.value || somenteVisualizacao.value) {
      return;
    }

    final criando = unidadeSelecionada.value == null;

    final unidadeId =
        int.tryParse(unidadeIdController.text.trim()) ?? 0;

    final descricao = descricaoController.text.trim();

    if (criando && unidadeId <= 0) {
      _mostrarAviso('Informe o ID da unidade.');
      return;
    }

    if (descricao.isEmpty) {
      _mostrarAviso('Informe a descrição.');
      return;
    }

    final model = UnidadeFormModel(
      unidadeId: unidadeId,
      descricao: descricao,
      status: unidadeAtiva.value,
    );

    salvando.value = true;

    try {
      final result = criando
          ? await _unidadeService.criar(model)
          : await _unidadeService.editar(
        unidadeSelecionada.value!.unidadeId,
        model,
      );

      if (result is Success<UnidadeModel>) {
        await listar();

        await _fecharSnackbarAntesDeVoltar();

        Get.back();

        Get.snackbar(
          'Sucesso',
          criando
              ? 'Unidade criada com sucesso.'
              : 'Unidade atualizada com sucesso.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
        );

        return;
      }

      if (result is Failure<UnidadeModel>) {
        Get.snackbar(
          'Erro',
          result.errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );

        return;
      }
    } finally {
      salvando.value = false;
    }
  }

  Future<void> _fecharSnackbarAntesDeVoltar() async {
    if (Get.isSnackbarOpen) {
      await Get.closeCurrentSnackbar();
    }
  }

  Future<void> desativar(UnidadeModel unidade) async {
    if (!administradorLogado.value) {
      return;
    }

    final confirmou = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Desativar unidade'),
        content: Text('Deseja desativar a unidade ${unidade.descricao}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Desativar'),
          ),
        ],
      ),
    );

    if (confirmou != true) {
      return;
    }

    final result = await _unidadeService.desativar(unidade.unidadeId);

    if (result is Success<void>) {
      await listar();

      Get.snackbar(
        'Sucesso',
        'Unidade desativada com sucesso.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );

      return;
    }

    if (result is Failure<void>) {
      Get.snackbar(
        'Erro',
        result.errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    }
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
}
