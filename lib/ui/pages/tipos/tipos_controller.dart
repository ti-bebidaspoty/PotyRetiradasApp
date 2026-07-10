import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/tipo_model.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/tipo_service.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';

class TiposController extends GetxController {
  final _tipoService = TipoService();

  final tipos = <TipoModel>[].obs;
  final carregando = false.obs;
  final salvando = false.obs;
  final administradorLogado = false.obs;

  final tipoSelecionado = Rxn<TipoModel>();
  final somenteVisualizacao = true.obs;

  final pesquisaController = TextEditingController();
  final descricaoController = TextEditingController();
  final quantidadeRetiradaController = TextEditingController();

  final termoPesquisa = ''.obs;

  List<TipoModel> get tiposFiltrados {
    final termo = termoPesquisa.value.trim().toLowerCase();

    if (termo.isEmpty) {
      return tipos;
    }

    return tipos.where((tipo) {
      return tipo.descricao.toLowerCase().contains(termo) ||
          tipo.quantidadeRetirada.toString().contains(termo);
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
    descricaoController.dispose();
    quantidadeRetiradaController.dispose();
    super.onClose();
  }

  Future<void> carregarPermissao() async {
    final admin = await Prefs.getBool('administrador');
    administradorLogado.value = admin ?? false;
  }

  Future<void> listar() async {
    carregando.value = true;

    try {
      final result = await _tipoService.listarTipos();

      if (result is Success<List<TipoModel>>) {
        tipos.value = result.data;
        return;
      }

      if (result is Failure<List<TipoModel>>) {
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

    tipoSelecionado.value = null;
    somenteVisualizacao.value = false;

    descricaoController.clear();
    quantidadeRetiradaController.clear();

    Get.toNamed(AppRoutes.tipoForm);
  }

  void abrirDetalhes(TipoModel tipo) {
    tipoSelecionado.value = tipo;
    somenteVisualizacao.value = !administradorLogado.value;

    preencherFormulario(tipo);

    Get.toNamed(AppRoutes.tipoForm);
  }

  void editar(TipoModel tipo) {
    if (!administradorLogado.value) {
      return;
    }

    tipoSelecionado.value = tipo;
    somenteVisualizacao.value = false;

    preencherFormulario(tipo);

    Get.toNamed(AppRoutes.tipoForm);
  }

  void preencherFormulario(TipoModel tipo) {
    descricaoController.text = tipo.descricao;
    quantidadeRetiradaController.text = tipo.quantidadeRetirada.toString();
  }

  Future<void> salvar() async {
    if (!administradorLogado.value || somenteVisualizacao.value) {
      return;
    }

    final descricao = descricaoController.text.trim();

    final quantidadeRetirada =
        int.tryParse(
          quantidadeRetiradaController.text.trim(),
        ) ??
            -1;

    final criando = tipoSelecionado.value == null;

    if (descricao.isEmpty) {
      _mostrarAviso('Informe a descrição.');
      return;
    }

    if (quantidadeRetirada < 0) {
      _mostrarAviso(
        'Informe uma quantidade de retirada válida.',
      );
      return;
    }

    final model = TipoFormModel(
      descricao: descricao,
      quantidadeRetirada: quantidadeRetirada,
    );

    salvando.value = true;

    try {
      final result = criando
          ? await _tipoService.criar(model)
          : await _tipoService.editar(
        tipoSelecionado.value!.tipoId,
        model,
      );

      if (result is Success<TipoModel>) {
        await listar();

        await _fecharSnackbarAntesDeVoltar();

        Get.back();

        Get.snackbar(
          'Sucesso',
          criando
              ? 'Tipo criado com sucesso.'
              : 'Tipo atualizado com sucesso.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
        );

        return;
      }

      if (result is Failure<TipoModel>) {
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

  Future<void> excluir(TipoModel tipo) async {
    if (!administradorLogado.value) {
      return;
    }

    final confirmou = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Excluir tipo'),
        content: Text('Deseja excluir o tipo ${tipo.descricao}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmou != true) {
      return;
    }

    final result = await _tipoService.excluir(tipo.tipoId);

    if (result is Success<void>) {
      await listar();

      Get.snackbar(
        'Sucesso',
        'Tipo excluído com sucesso.',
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
