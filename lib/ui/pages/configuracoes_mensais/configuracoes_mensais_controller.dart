import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/configuracao_mensal_produto_model.dart';
import 'package:potyretiradasapp/data/models/produto_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/unidade_model.dart';
import 'package:potyretiradasapp/data/services/arquivo_service.dart';
import 'package:potyretiradasapp/data/services/configuracao_mensal_produto_service.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/produto_service.dart';
import 'package:potyretiradasapp/data/services/relatorio_configuracoes_mensais_pdf_service.dart';
import 'package:potyretiradasapp/data/services/unidade_service.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';

class ConfiguracoesMensaisController extends GetxController {
  final _configuracaoService = ConfiguracaoMensalProdutoService();
  final _unidadeService = UnidadeService();
  final _produtoService = ProdutoService();
  final _relatorioPdfService = RelatorioConfiguracoesMensaisPdfService();
  final _arquivoService = ArquivoService();

  final configuracoes = <ConfiguracaoMensalProdutoModel>[].obs;
  final unidades = <UnidadeModel>[].obs;
  final produtos = <ProdutoModel>[].obs;

  final carregando = false.obs;
  final salvando = false.obs;
  final gerandoPdf = false.obs;
  final administradorLogado = false.obs;
  final unidadeIdLogada = RxnInt();

  final configuracaoSelecionada = Rxn<ConfiguracaoMensalProdutoModel>();
  final somenteVisualizacao = true.obs;

  final pesquisaController = TextEditingController();
  final anoMesController = TextEditingController();
  final minimoController = TextEditingController();
  final maximoController = TextEditingController();

  final termoPesquisa = ''.obs;
  final filtroAnoMes = ''.obs;
  final filtroAnoMesListaController = TextEditingController();
  final unidadeIdSelecionada = RxnInt();
  final produtoIdSelecionado = RxnString();

  List<ConfiguracaoMensalProdutoModel> get configuracoesFiltradas {
    final anoMesFiltro = filtroAnoMes.value.trim();
    final termo = termoPesquisa.value.trim().toLowerCase();

    var lista = configuracoes.toList();

    // Filtro por ano/mês
    if (anoMesFiltro.isNotEmpty && _anoMesValido(anoMesFiltro)) {
      lista = lista.where((c) => c.anoMes == anoMesFiltro).toList();
    }

    if (termo.isEmpty) {
      return lista;
    }

    return lista.where((configuracao) {
      return configuracao.anoMes.toLowerCase().contains(termo) ||
          configuracao.anoMesFormatado.toLowerCase().contains(termo) ||
          configuracao.unidadeId.toString().contains(termo) ||
          (configuracao.unidadeDescricao ?? '').toLowerCase().contains(termo) ||
          configuracao.produtoId.toLowerCase().contains(termo) ||
          (configuracao.produtoDescricao ?? '').toLowerCase().contains(termo) ||
          configuracao.minimo.toString().contains(termo) ||
          configuracao.maximo.toString().contains(termo);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    filtroAnoMesListaController.text = _anoMesAtual();
    filtroAnoMes.value = _anoMesAtual();
    inicializar();
  }

  @override
  void onClose() {
    pesquisaController.dispose();
    anoMesController.dispose();
    minimoController.dispose();
    maximoController.dispose();
    filtroAnoMesListaController.dispose();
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

      if (unidades.isNotEmpty) {
        unidadeIdSelecionada.value = unidades.first.unidadeId;
      }
    }

    final produtosResult = await _produtoService.listarProdutos();

    if (produtosResult is Success<List<ProdutoModel>>) {
      produtos.value = produtosResult.data.where((p) => p.status).toList();
    }
  }

  Future<void> listar({bool exibirLoading = true}) async {
    if (exibirLoading) {
      carregando.value = true;
    }

    try {
      final unidadeLogada = unidadeIdLogada.value;

      if (unidadeLogada == null || unidadeLogada <= 0) {
        configuracoes.clear();
        _mostrarErro('Não foi possível identificar a unidade do usuário logado.');
        return;
      }

      final result = await _configuracaoService.listar();

      if (result is Success<List<ConfiguracaoMensalProdutoModel>>) {
        configuracoes.value = result.data
            .where((configuracao) => configuracao.unidadeId == unidadeLogada)
            .toList();
        return;
      }

      if (result is Failure<List<ConfiguracaoMensalProdutoModel>>) {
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
  }

  void limparPesquisa() {
    pesquisaController.clear();
    termoPesquisa.value = '';
  }

  void selecionarFiltroAnoMes(String anoMes) {
    filtroAnoMesListaController.text = anoMes;
    filtroAnoMes.value = anoMes;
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

    configuracaoSelecionada.value = null;
    somenteVisualizacao.value = false;

    anoMesController.text = _anoMesAtual();
    minimoController.text = '0';
    maximoController.text = '0';

    unidadeIdSelecionada.value = unidadeLogada;
    produtoIdSelecionado.value = null;

    Get.toNamed(AppRoutes.configuracaoMensalForm);
  }

  void abrirDetalhes(ConfiguracaoMensalProdutoModel configuracao) {
    if (configuracao.unidadeId != unidadeIdLogada.value) {
      _mostrarAviso('Você só pode visualizar configurações da sua unidade.');
      return;
    }

    configuracaoSelecionada.value = configuracao;
    somenteVisualizacao.value = !administradorLogado.value;

    preencherFormulario(configuracao);

    Get.toNamed(AppRoutes.configuracaoMensalForm);
  }

  void editar(ConfiguracaoMensalProdutoModel configuracao) {
    if (!administradorLogado.value) {
      return;
    }

    if (configuracao.unidadeId != unidadeIdLogada.value) {
      _mostrarAviso('Você só pode editar configurações da sua unidade.');
      return;
    }

    configuracaoSelecionada.value = configuracao;
    somenteVisualizacao.value = false;

    preencherFormulario(configuracao);

    Get.toNamed(AppRoutes.configuracaoMensalForm);
  }

  // Produtos que ainda não possuem configuração cadastrada para o anoMes/unidade informados.
  List<ProdutoModel> produtosDisponiveisParaAnoMes(String anoMes) {
    final unidadeId = unidadeIdSelecionada.value;
    final configuracaoAtual = configuracaoSelecionada.value;

    final produtosConfigurados = configuracoes
        .where((c) =>
    c.anoMes == anoMes &&
        c.unidadeId == unidadeId &&
        c.configuracaoMensalId != configuracaoAtual?.configuracaoMensalId)
        .map((c) => c.produtoId)
        .toSet();

    return produtos
        .where((p) => !produtosConfigurados.contains(p.produtoId))
        .toList();
  }

  void preencherFormulario(ConfiguracaoMensalProdutoModel configuracao) {
    anoMesController.text = configuracao.anoMes;
    unidadeIdSelecionada.value = configuracao.unidadeId;
    produtoIdSelecionado.value = configuracao.produtoId;
    minimoController.text = configuracao.minimo.toString();
    maximoController.text = configuracao.maximo.toString();
  }

  Future<void> salvar() async {
    if (!administradorLogado.value || somenteVisualizacao.value) {
      return;
    }

    final criando = configuracaoSelecionada.value == null;
    final unidadeLogada = unidadeIdLogada.value;

    if (unidadeLogada == null || unidadeLogada <= 0) {
      _mostrarErro(
        'Não foi possível identificar a unidade do usuário logado.',
      );
      return;
    }

    if (!criando &&
        configuracaoSelecionada.value!.unidadeId != unidadeLogada) {
      _mostrarAviso(
        'Você só pode alterar configurações da sua unidade.',
      );
      return;
    }

    final anoMes = anoMesController.text.trim();

    final unidadeId = unidadeLogada;
    unidadeIdSelecionada.value = unidadeId;

    final produtoId = produtoIdSelecionado.value ?? '';
    final minimoTexto = minimoController.text.trim();
    final maximoTexto = maximoController.text.trim();

    final minimo =
    minimoTexto.isEmpty ? 0 : int.tryParse(minimoTexto) ?? -1;

    final maximo =
    maximoTexto.isEmpty ? 0 : int.tryParse(maximoTexto) ?? -1;

    if (!_anoMesValido(anoMes)) {
      _mostrarAviso(
        'Informe o ano/mês no formato AAAAMM. Exemplo: 202606.',
      );
      return;
    }

    if (unidadeId <= 0) {
      _mostrarAviso('Informe a unidade.');
      return;
    }

    if (produtoId.isEmpty) {
      _mostrarAviso('Informe o produto.');
      return;
    }

    if (minimo < 0) {
      _mostrarAviso('Informe o mínimo.');
      return;
    }

    if (maximo < 0) {
      _mostrarAviso('Informe o máximo.');
      return;
    }

    if (maximo < minimo) {
      _mostrarAviso(
        'O máximo não pode ser menor que o mínimo.',
      );
      return;
    }

    final model = ConfiguracaoMensalProdutoFormModel(
      anoMes: anoMes,
      unidadeId: unidadeId,
      produtoId: produtoId,
      minimo: minimo,
      maximo: maximo,
    );

    salvando.value = true;

    try {
      final result = criando
          ? await _configuracaoService.criar(model)
          : await _configuracaoService.editar(
        configuracaoSelecionada
            .value!
            .configuracaoMensalId,
        model,
      );

      if (result is Success<ConfiguracaoMensalProdutoModel>) {
        await listar();

        await _fecharSnackbarAntesDeVoltar();

        Get.back();

        Get.snackbar(
          'Sucesso',
          criando
              ? 'Configuração criada com sucesso.'
              : 'Configuração atualizada com sucesso.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
        );

        return;
      }

      if (result is Failure<ConfiguracaoMensalProdutoModel>) {
        _mostrarErro(result.errorMessage);
        return;
      }
    } finally {
      salvando.value = false;
    }
  }

  Future<void> excluir(ConfiguracaoMensalProdutoModel configuracao) async {
    if (!administradorLogado.value) {
      return;
    }

    if (configuracao.unidadeId != unidadeIdLogada.value) {
      _mostrarAviso('Você só pode excluir configurações da sua unidade.');
      return;
    }

    final confirmou = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Excluir configuração'),
        content: Text(
          'Deseja excluir a configuração de ${configuracao.anoMesFormatado} para o produto ${configuracao.produtoDescricao ?? configuracao.produtoId}?',
        ),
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

    final result = await _configuracaoService.excluir(
      configuracao.configuracaoMensalId,
    );

    if (result is Success<void>) {
      await listar();

      Get.snackbar(
        'Sucesso',
        'Configuração excluída com sucesso.',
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

  // Configurações do ano/mês filtrado, ordenadas por produto, usadas no relatório PDF.
  List<ConfiguracaoMensalProdutoModel> get configuracoesRelatorio {
    final anoMes = filtroAnoMes.value.trim();

    if (!_anoMesValido(anoMes)) {
      return [];
    }

    final lista =
        configuracoes.where((c) => c.anoMes == anoMes).toList();

    lista.sort(
      (a, b) => (a.produtoDescricao ?? a.produtoId)
          .toLowerCase()
          .compareTo((b.produtoDescricao ?? b.produtoId).toLowerCase()),
    );

    return lista;
  }

  String get anoMesFormatadoRelatorio {
    final anoMes = filtroAnoMes.value.trim();

    if (anoMes.length != 6) {
      return anoMes;
    }

    return '${anoMes.substring(4, 6)}/${anoMes.substring(0, 4)}';
  }

  String get nomeArquivoRelatorio {
    final anoMes = filtroAnoMes.value.trim();

    if (anoMes.length != 6) {
      return 'configuracoes_mensais';
    }

    final ano = anoMes.substring(0, 4);
    final mes = anoMes.substring(4, 6);

    return 'configuracoes_mensais_${mes}_$ano';
  }

  Future<void> gerarRelatorioMensalPdf() async {
    if (gerandoPdf.value) {
      return;
    }

    final anoMes = filtroAnoMes.value.trim();

    if (!_anoMesValido(anoMes)) {
      _mostrarAviso(
        'Informe o ano/mês no formato AAAAMM. Exemplo: 202606.',
      );
      return;
    }

    final lista = configuracoesRelatorio;

    if (lista.isEmpty) {
      _mostrarAviso(
        'Não existem configurações para gerar o relatório do período selecionado.',
      );
      return;
    }

    gerandoPdf.value = true;

    try {
      final unidadeDescricao = lista.first.unidadeDescricao ??
          'Unidade ${lista.first.unidadeId}';

      final bytes = await _relatorioPdfService.gerarRelatorioMensal(
        anoMes: anoMes,
        anoMesFormatado: anoMesFormatadoRelatorio,
        unidadeDescricao: unidadeDescricao,
        configuracoes: lista,
      );

      final resultado = await _arquivoService.salvarPdf(
        bytes: bytes,
        nomeArquivoSemExtensao: nomeArquivoRelatorio,
      );

      if (resultado == null) {
        Get.snackbar(
          'Salvamento cancelado',
          'O arquivo não foi salvo.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      Get.snackbar(
        'Relatório salvo',
        'O arquivo $nomeArquivoRelatorio.pdf foi salvo com sucesso.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );
    } catch (error, stackTrace) {
      debugPrint('Erro ao salvar o relatório: $error');
      debugPrintStack(stackTrace: stackTrace);

      _mostrarErro('Não foi possível salvar o relatório de configurações.');
    } finally {
      gerandoPdf.value = false;
    }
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

    if (ano < 2000 || ano > 2100) {
      return false;
    }

    if (mes < 1 || mes > 12) {
      return false;
    }

    return true;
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

  void incrementarMinimo() {
    _alterarQuantidade(minimoController, 1);
  }

  void decrementarMinimo() {
    _alterarQuantidade(minimoController, -1);
  }

  void incrementarMaximo() {
    _alterarQuantidade(maximoController, 1);
  }

  void decrementarMaximo() {
    _alterarQuantidade(maximoController, -1);
  }

  void _alterarQuantidade(TextEditingController controller, int valor) {
    final atual = int.tryParse(controller.text.trim()) ?? 0;
    final novoValor = atual + valor;

    if (novoValor < 0) {
      controller.text = '0';
      return;
    }

    controller.text = novoValor.toString();
  }

  Future<void> _fecharSnackbarAntesDeVoltar() async {
    if (Get.isSnackbarOpen) {
      await Get.closeCurrentSnackbar();
    }
  }
}