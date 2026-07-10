import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/colaborador_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/tipo_model.dart';
import 'package:potyretiradasapp/data/models/unidade_model.dart';
import 'package:potyretiradasapp/data/services/colaborador_service.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/tipo_service.dart';
import 'package:potyretiradasapp/data/services/unidade_service.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';

class ColaboradoresController extends GetxController {
  final _colaboradorService = ColaboradorService();
  final _unidadeService = UnidadeService();
  final _tipoService = TipoService();

  final colaboradores = <ColaboradorModel>[].obs;
  final unidades = <UnidadeModel>[].obs;
  final tipos = <TipoModel>[].obs;

  final carregando = false.obs;
  final salvando = false.obs;
  final administradorLogado = false.obs;
  final unidadeIdLogada = RxnInt();

  final colaboradorSelecionado = Rxn<ColaboradorModel>();
  final somenteVisualizacao = true.obs;

  final pesquisaController = TextEditingController();
  final codigoAlternativoController = TextEditingController();
  final nomeController = TextEditingController();

  final termoPesquisa = ''.obs;
  final colaboradorAtivo = true.obs;
  final unidadeIdSelecionada = RxnInt();
  final tipoIdSelecionado = RxnString();

  final paginaAtual = 1.obs;
  final itensPorPagina = 20.obs;

  List<ColaboradorModel> get colaboradoresFiltrados {
    final termo = termoPesquisa.value.trim().toLowerCase();

    if (termo.isEmpty) {
      return colaboradores;
    }

    return colaboradores.where((colaborador) {
      final statusTexto = colaborador.status ? 'ativo' : 'inativo';

      return colaborador.nome.toLowerCase().contains(termo) ||
          colaborador.colaboradorId.toLowerCase().contains(termo) ||
          colaborador.codigoAlternativo.toString().contains(termo) ||
          colaborador.unidadeId.toString().contains(termo) ||
          colaborador.tipoId.toLowerCase().contains(termo) ||
          (colaborador.tipoDescricao ?? '').toLowerCase().contains(termo) ||
          statusTexto.contains(termo);
    }).toList();
  }

  int get totalPaginas {
    final total = colaboradoresFiltrados.length;

    if (total == 0) {
      return 1;
    }

    return (total / itensPorPagina.value).ceil();
  }

  List<ColaboradorModel> get colaboradoresPaginados {
    final filtrados = colaboradoresFiltrados;

    if (filtrados.isEmpty) {
      return [];
    }

    final pagina = paginaAtual.value.clamp(1, totalPaginas).toInt();
    final inicio = (pagina - 1) * itensPorPagina.value;
    final fim = (inicio + itensPorPagina.value).clamp(0, filtrados.length).toInt();

    return filtrados.sublist(inicio, fim);
  }

  @override
  void onInit() {
    super.onInit();
    inicializar();
  }

  @override
  void onClose() {
    pesquisaController.dispose();
    codigoAlternativoController.dispose();
    nomeController.dispose();
    super.onClose();
  }

  Future<void> inicializar() async {
    carregando.value = true;

    try {
      await carregarUsuarioLogado();
      await carregarCombos();
      await listar(exibirLoading: false);
    } finally {
      carregando.value = false;
    }
  }

  Future<void> carregarUsuarioLogado() async {
    final admin = await Prefs.getBool('administrador');
    final unidadeId = await Prefs.getInt('unidadeId');

    administradorLogado.value = admin ?? false;
    unidadeIdLogada.value = unidadeId;

    if (unidadeId != null && unidadeId > 0) {
      unidadeIdSelecionada.value = unidadeId;
    }
  }

  Future<void> carregarPermissao() async {
    await carregarUsuarioLogado();
  }

  Future<void> carregarCombos() async {
    final unidadeLogada = unidadeIdLogada.value;

    final unidadesResult = await _unidadeService.listarUnidades();

    if (unidadesResult is Success<List<UnidadeModel>>) {
      unidades.value = unidadesResult.data
          .where(
            (u) =>
        u.status &&
            unidadeLogada != null &&
            u.unidadeId == unidadeLogada,
      )
          .toList();

      if (unidadeLogada != null && unidadeLogada > 0) {
        unidadeIdSelecionada.value = unidadeLogada;
      }
    }

    final tiposResult = await _tipoService.listarTipos();

    if (tiposResult is Success<List<TipoModel>>) {
      tipos.value = tiposResult.data;
    }
  }

  Future<void> listar({bool exibirLoading = true}) async {
    if (exibirLoading) {
      carregando.value = true;
    }

    try {
      final unidadeLogada = unidadeIdLogada.value;

      if (unidadeLogada == null || unidadeLogada <= 0) {
        colaboradores.clear();
        paginaAtual.value = 1;
        _mostrarErro('Não foi possível identificar a unidade do usuário logado.');
        return;
      }

      final result = await _colaboradorService.listarColaboradores();

      if (result is Success<List<ColaboradorModel>>) {
        colaboradores.value = result.data
            .where((colaborador) => colaborador.unidadeId == unidadeLogada)
            .toList();

        paginaAtual.value = 1;
        return;
      }

      if (result is Failure<List<ColaboradorModel>>) {
        colaboradores.clear();
        paginaAtual.value = 1;
        _mostrarErro(result.errorMessage);
      }
    } finally {
      if (exibirLoading) {
        carregando.value = false;
      }
    }
  }

  void pesquisar(String value) {
    termoPesquisa.value = value;
    paginaAtual.value = 1;
  }

  void limparPesquisa() {
    pesquisaController.clear();
    termoPesquisa.value = '';
    paginaAtual.value = 1;
  }

  void proximaPagina() {
    if (paginaAtual.value < totalPaginas) {
      paginaAtual.value++;
    }
  }

  void paginaAnterior() {
    if (paginaAtual.value > 1) {
      paginaAtual.value--;
    }
  }

  void alterarItensPorPagina(int quantidade) {
    itensPorPagina.value = quantidade;
    paginaAtual.value = 1;
  }

  void novo() {
    if (!administradorLogado.value) {
      return;
    }

    final unidadeLogada = unidadeIdLogada.value;

    if (unidadeLogada == null || unidadeLogada <= 0) {
      _mostrarErro('Não foi possível identificar a unidade do usuário logado.');
      return;
    }

    colaboradorSelecionado.value = null;
    somenteVisualizacao.value = false;

    codigoAlternativoController.clear();
    nomeController.clear();

    unidadeIdSelecionada.value = unidadeLogada;
    tipoIdSelecionado.value = null;
    colaboradorAtivo.value = true;

    Get.toNamed(AppRoutes.colaboradorForm);
  }

  void abrirDetalhes(ColaboradorModel colaborador) {
    if (colaborador.unidadeId != unidadeIdLogada.value) {
      _mostrarAviso('Você só pode visualizar colaboradores da sua unidade.');
      return;
    }

    colaboradorSelecionado.value = colaborador;
    somenteVisualizacao.value = !administradorLogado.value;

    preencherFormulario(colaborador);

    Get.toNamed(AppRoutes.colaboradorForm);
  }

  void editar(ColaboradorModel colaborador) {
    if (!administradorLogado.value) {
      return;
    }

    if (colaborador.unidadeId != unidadeIdLogada.value) {
      _mostrarAviso('Você só pode editar colaboradores da sua unidade.');
      return;
    }

    colaboradorSelecionado.value = colaborador;
    somenteVisualizacao.value = false;

    preencherFormulario(colaborador);

    Get.toNamed(AppRoutes.colaboradorForm);
  }

  void preencherFormulario(ColaboradorModel colaborador) {
    codigoAlternativoController.text =
        colaborador.codigoAlternativo?.toString() ?? '';
    nomeController.text = colaborador.nome;

    unidadeIdSelecionada.value = colaborador.unidadeId;
    tipoIdSelecionado.value = colaborador.tipoId;
    colaboradorAtivo.value = colaborador.status;
  }

  Future<void> salvar() async {
    if (!administradorLogado.value || somenteVisualizacao.value) {
      return;
    }

    final criando = colaboradorSelecionado.value == null;
    final unidadeLogada = unidadeIdLogada.value;

    if (unidadeLogada == null || unidadeLogada <= 0) {
      _mostrarErro(
        'Não foi possível identificar a unidade do usuário logado.',
      );
      return;
    }

    if (!criando &&
        colaboradorSelecionado.value!.unidadeId != unidadeLogada) {
      _mostrarAviso(
        'Você só pode alterar colaboradores da sua unidade.',
      );
      return;
    }

    final codigoAlternativoTexto =
    codigoAlternativoController.text.trim();

    final codigoAlternativo = codigoAlternativoTexto.isEmpty
        ? null
        : int.tryParse(codigoAlternativoTexto);

    final nome = nomeController.text.trim();
    final unidadeId = unidadeLogada;
    final tipoId = tipoIdSelecionado.value ?? '';

    unidadeIdSelecionada.value = unidadeId;

    if (nome.isEmpty) {
      _mostrarAviso('Informe o nome.');
      return;
    }

    if (unidadeId <= 0) {
      _mostrarAviso('Informe a unidade.');
      return;
    }

    if (tipoId.isEmpty) {
      _mostrarAviso('Informe o tipo.');
      return;
    }

    if (codigoAlternativoTexto.isNotEmpty &&
        codigoAlternativo == null) {
      _mostrarAviso(
        'Informe um código alternativo válido.',
      );
      return;
    }

    final model = ColaboradorFormModel(
      codigoAlternativo: codigoAlternativo,
      nome: nome,
      unidadeId: unidadeId,
      tipoId: tipoId,
      status: colaboradorAtivo.value,
    );

    salvando.value = true;

    try {
      final result = criando
          ? await _colaboradorService.criar(model)
          : await _colaboradorService.editar(
        colaboradorSelecionado.value!.colaboradorId,
        model,
      );

      if (result is Success<ColaboradorModel>) {
        await listar();

        await _fecharSnackbarAntesDeVoltar();

        Get.back();

        Get.snackbar(
          'Sucesso',
          criando
              ? 'Colaborador criado com sucesso.'
              : 'Colaborador atualizado com sucesso.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
        );

        return;
      }

      if (result is Failure<ColaboradorModel>) {
        _mostrarErro(result.errorMessage);
        return;
      }
    } finally {
      salvando.value = false;
    }
  }

  Future<void> desativar(ColaboradorModel colaborador) async {
    if (!administradorLogado.value) {
      return;
    }

    if (colaborador.unidadeId != unidadeIdLogada.value) {
      _mostrarAviso('Você só pode desativar colaboradores da sua unidade.');
      return;
    }

    final confirmou = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Desativar colaborador'),
        content: Text('Deseja desativar ${colaborador.nome}?'),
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

    final result = await _colaboradorService.desativar(
      colaborador.colaboradorId,
    );

    if (result is Success<void>) {
      await listar();

      Get.snackbar(
        'Sucesso',
        'Colaborador desativado com sucesso.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );

      return;
    }

    if (result is Failure<void>) {
      _mostrarErro(result.errorMessage);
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

  void _mostrarErro(String mensagem) {
    Get.snackbar(
      'Erro',
      mensagem,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
    );
  }

  Future<void> _fecharSnackbarAntesDeVoltar() async {
    if (Get.isSnackbarOpen) {
      await Get.closeCurrentSnackbar();
    }
  }
}