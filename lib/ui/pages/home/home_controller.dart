import 'package:potyretiradasapp/core/utils/competencia.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/historico_retirada_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/autenticacao_service.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/retirada_mensal_service.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';

class HomeController extends GetxController {
  final _autenticacaoService = AutenticacaoService();
  final _retiradaMensalService = RetiradaMensalService();

  final nomeUsuario = ''.obs;
  final loginUsuario = ''.obs;
  final administrador = false.obs;
  final unidadeId = 0.obs;

  final carregandoResumo = false.obs;
  final anoMesAtual = ''.obs;
  final retiradasMes = <HistoricoRetiradaModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    carregarDados();
  }

  Future<void> carregarDados() async {
    await carregarUsuario();
    await carregarResumoAnoMesAtual();
  }

  Future<void> carregarUsuario() async {
    final nome = await Prefs.getString('nome');
    final login = await Prefs.getString('login');
    final admin = await Prefs.getBool('administrador');
    final unidade = await Prefs.getInt('unidadeId');

    nomeUsuario.value = nome?.isNotEmpty == true ? nome! : 'Usuário';
    loginUsuario.value = login?.isNotEmpty == true ? login! : '';
    administrador.value = admin ?? false;
    unidadeId.value = unidade ?? 0;
  }

  Future<void> carregarResumoAnoMesAtual({String? competencia}) async {
    if (carregandoResumo.value) return;
    final anoMes = competencia ??
        (Competencia.valida(anoMesAtual.value) ? anoMesAtual.value : _anoMesAtual());
    if (!Competencia.valida(anoMes)) return;

    anoMesAtual.value = anoMes;
    carregandoResumo.value = true;

    try {
      if (unidadeId.value <= 0) {
        await carregarUsuario();
      }

      final unidadeUsuarioLogado = unidadeId.value;

      if (unidadeUsuarioLogado <= 0) {
        retiradasMes.clear();
        return;
      }

      final result = await _retiradaMensalService.listarPorAnoMes(
        anoMes: anoMes,
      );

      if (result is Success<List<HistoricoRetiradaModel>>) {
        final listaFiltrada = result.data
            .where((retirada) => retirada.unidadeId == unidadeUsuarioLogado)
            .toList();

        retiradasMes.value = listaFiltrada;
        return;
      }

      retiradasMes.clear();
    } catch (_) {
      retiradasMes.clear();
    } finally {
      carregandoResumo.value = false;
    }
  }

  int get quantidadeRetiradasMes {
    return retiradasMes.length;
  }

  int get quantidadeTotalItensMes {
    return resumoProdutosMes.fold<int>(
      0,
          (total, produto) => total + produto.quantidadeTotal,
    );
  }

  List<ProdutoResumoHistoricoModel> get resumoProdutosMes {
    final acumulado = <String, ProdutoResumoHistoricoModel>{};

    for (final retirada in retiradasMes) {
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
          (a, b) => b.quantidadeTotal.compareTo(a.quantidadeTotal),
    );

    return lista;
  }

  int unidadesPorPacoteProduto(
      ProdutoResumoHistoricoModel produto,
      ) {
    final descricao =
    (produto.produtoDescricao ?? '')
        .trim()
        .toLowerCase();

    // cerveja = pacote com 12 unidades
    if (descricao.contains('cerveja')) {
      return 12;
    }

    // Demais produtos = pacote com 6 unidades
    return 6;
  }

  int quantidadeTotalUnidadesProduto(
      ProdutoResumoHistoricoModel produto,
      ) {
    final unidadesPorPacote =
    unidadesPorPacoteProduto(produto);

    return produto.quantidadeTotal * unidadesPorPacote;
  }

  String get anoMesAtualFormatado {
    return Competencia.formatar(anoMesAtual.value);
  }

  String _anoMesAtual() {
    return Competencia.atual();
  }

  Future<void> sair() async {
    final result = await _autenticacaoService.deslogar();

    if (result is Success) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    await Prefs.deleteAll();
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> atualizarHome() async {
    await carregarUsuario();
    await carregarResumoAnoMesAtual();
  }

  void _fecharDrawerSeAberto() {
    Get.back();
  }

  void irParaHome() {
    _fecharDrawerSeAberto();
  }

  Future<void> irParaNovaRetirada() async {
    _fecharDrawerSeAberto();

    await Get.toNamed(AppRoutes.novaRetirada);

    await atualizarHome();
  }

  Future<void> irParaHistoricoRetiradas() async {
    _fecharDrawerSeAberto();

    await Get.toNamed(AppRoutes.historicoRetiradas);

    await atualizarHome();
  }

  Future<void> irParaUnidades() async {
    _fecharDrawerSeAberto();

    await Get.toNamed(AppRoutes.unidades);

    await atualizarHome();
  }

  Future<void> irParaColaboradores() async {
    _fecharDrawerSeAberto();

    await Get.toNamed(AppRoutes.colaboradores);

    await atualizarHome();
  }

  Future<void> irParaTipos() async {
    _fecharDrawerSeAberto();

    await Get.toNamed(AppRoutes.tipos);

    await atualizarHome();
  }

  Future<void> irParaUsuarios() async {
    _fecharDrawerSeAberto();

    await Get.toNamed(AppRoutes.usuarios);

    await atualizarHome();
  }

  Future<void> irParaProdutos() async {
    _fecharDrawerSeAberto();

    await Get.toNamed(AppRoutes.produtos);

    await atualizarHome();
  }

  Future<void> irParaConfiguracoesMensais() async {
    _fecharDrawerSeAberto();

    await Get.toNamed(AppRoutes.configuracoesMensais);

    await atualizarHome();
  }
}