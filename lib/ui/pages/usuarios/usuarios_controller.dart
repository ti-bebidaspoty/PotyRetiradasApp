import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/unidade_model.dart';
import 'package:potyretiradasapp/data/models/usuario_model.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/unidade_service.dart';
import 'package:potyretiradasapp/data/services/usuario_service.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';

class UsuariosController extends GetxController {
  final _usuarioService = UsuarioService();
  final _unidadeService = UnidadeService();

  final usuarios = <UsuarioModel>[].obs;
  final unidades = <UnidadeModel>[].obs;

  final carregando = false.obs;
  final salvando = false.obs;
  final carregandoUnidades = false.obs;
  final administradorLogado = false.obs;

  final usuarioSelecionado = Rxn<UsuarioModel>();
  final somenteVisualizacao = true.obs;

  final nomeController = TextEditingController();
  final usuarioController = TextEditingController();
  final senhaController = TextEditingController();
  final pesquisaController = TextEditingController();

  final senhaVisivel = false.obs;
  final usuarioAdministrador = false.obs;
  final usuarioAtivo = true.obs;
  final termoPesquisa = ''.obs;
  final unidadeSelecionadaId = RxnInt();

  List<UsuarioModel> get usuariosFiltrados {
    final termo = termoPesquisa.value.trim().toLowerCase();

    if (termo.isEmpty) {
      return usuarios;
    }

    return usuarios.where((usuario) {
      final unidadeDescricao = obterDescricaoUnidade(usuario.unidadeId).toLowerCase();

      return usuario.nome.toLowerCase().contains(termo) ||
          usuario.usuario.toLowerCase().contains(termo) ||
          usuario.unidadeId.toString().contains(termo) ||
          unidadeDescricao.contains(termo) ||
          (usuario.administrador ? 'administrador' : 'usuario').contains(termo) ||
          (usuario.status ? 'ativo' : 'inativo').contains(termo);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    carregarDadosIniciais();
  }

  Future<void> carregarDadosIniciais() async {
    carregando.value = true;

    try {
      await carregarPermissao();
      await listarUnidades(exibirLoading: false);
      await listar(exibirLoading: false);
    } finally {
      carregando.value = false;
    }
  }

  @override
  void onClose() {
    nomeController.dispose();
    usuarioController.dispose();
    senhaController.dispose();
    pesquisaController.dispose();
    super.onClose();
  }

  Future<void> carregarPermissao() async {
    final admin = await Prefs.getBool('administrador');
    administradorLogado.value = admin ?? false;
  }

  Future<void> listar({bool exibirLoading = true}) async {
    if (exibirLoading) {
      carregando.value = true;
    }

    try {
      final result = await _usuarioService.listarUsuarios();

      if (result is Success<List<UsuarioModel>>) {
        usuarios.value = result.data;
        return;
      }

      if (result is Failure<List<UsuarioModel>>) {
        _mostrarErro(result.errorMessage);
      }
    } finally {
      if (exibirLoading) {
        carregando.value = false;
      }
    }
  }

  Future<void> listarUnidades({bool exibirLoading = true}) async {
    if (exibirLoading) {
      carregandoUnidades.value = true;
    }

    try {
      final result = await _unidadeService.listarUnidades();

      if (result is Success<List<UnidadeModel>>) {
        unidades.value = result.data;
        return;
      }

      if (result is Failure<List<UnidadeModel>>) {
        _mostrarErro(result.errorMessage);
      }
    } finally {
      if (exibirLoading) {
        carregandoUnidades.value = false;
      }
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

    usuarioSelecionado.value = null;
    somenteVisualizacao.value = false;

    nomeController.clear();
    usuarioController.clear();
    senhaController.clear();
    unidadeSelecionadaId.value = null;

    usuarioAdministrador.value = false;
    usuarioAtivo.value = true;
    senhaVisivel.value = false;

    Get.toNamed(AppRoutes.usuarioForm);
  }

  void abrirDetalhes(UsuarioModel usuario) {
    usuarioSelecionado.value = usuario;
    somenteVisualizacao.value = !administradorLogado.value;

    preencherFormulario(usuario);

    Get.toNamed(AppRoutes.usuarioForm);
  }

  void editar(UsuarioModel usuario) {
    if (!administradorLogado.value) {
      return;
    }

    usuarioSelecionado.value = usuario;
    somenteVisualizacao.value = false;

    preencherFormulario(usuario);

    Get.toNamed(AppRoutes.usuarioForm);
  }

  void preencherFormulario(UsuarioModel usuario) {
    nomeController.text = usuario.nome;
    usuarioController.text = usuario.usuario;
    senhaController.clear();
    unidadeSelecionadaId.value = usuario.unidadeId;

    usuarioAdministrador.value = usuario.administrador;
    usuarioAtivo.value = usuario.status;
    senhaVisivel.value = false;
  }

  void alternarSenhaVisivel() {
    senhaVisivel.value = !senhaVisivel.value;
  }

  Future<void> salvar() async {
    if (!administradorLogado.value || somenteVisualizacao.value) {
      return;
    }

    final nome = nomeController.text.trim();
    final login = usuarioController.text.trim().toLowerCase();
    final senha = senhaController.text.trim();
    final unidadeId = unidadeSelecionadaId.value ?? 0;

    final criando = usuarioSelecionado.value == null;

    if (nome.isEmpty) {
      _mostrarAviso('Informe o nome.');
      return;
    }

    if (login.isEmpty) {
      _mostrarAviso('Informe o usuário.');
      return;
    }

    if (criando && senha.isEmpty) {
      _mostrarAviso('Informe a senha.');
      return;
    }

    if (senha.isNotEmpty && senha.length < 6) {
      _mostrarAviso(
        'A senha deve possuir no mínimo 6 caracteres.',
      );
      return;
    }

    if (unidadeId <= 0) {
      _mostrarAviso('Informe a unidade.');
      return;
    }

    final model = UsuarioFormModel(
      nome: nome,
      usuario: login,
      senha: senha.isEmpty ? null : senha,
      administrador: usuarioAdministrador.value,
      status: usuarioAtivo.value,
      unidadeId: unidadeId,
    );

    salvando.value = true;

    try {
      final result = criando
          ? await _usuarioService.criar(model)
          : await _usuarioService.editar(
        usuarioSelecionado.value!.usuarioId,
        model,
      );

      if (result is Success<UsuarioModel>) {
        await listar();

        await _fecharSnackbarAntesDeVoltar();

        Get.back();

        Get.snackbar(
          'Sucesso',
          criando
              ? 'Usuário criado com sucesso.'
              : 'Usuário atualizado com sucesso.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
        );

        return;
      }

      if (result is Failure<UsuarioModel>) {
        _mostrarErro(result.errorMessage);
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

  Future<void> desativar(UsuarioModel usuario) async {
    if (!administradorLogado.value) {
      return;
    }

    final confirmou = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Desativar usuário'),
        content: Text('Deseja desativar o usuário ${usuario.nome}?'),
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

    final result = await _usuarioService.desativar(usuario.usuarioId);

    if (result is Success<void>) {
      await listar();

      Get.snackbar(
        'Sucesso',
        'Usuário desativado com sucesso.',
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

  String obterDescricaoUnidade(int? unidadeId) {
    if (unidadeId == null || unidadeId <= 0) {
      return '';
    }

    final unidadesEncontradas = unidades.where(
          (unidade) => unidade.unidadeId == unidadeId,
    );

    if (unidadesEncontradas.isEmpty) {
      return 'Unidade $unidadeId';
    }

    return unidadesEncontradas.first.descricao;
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
