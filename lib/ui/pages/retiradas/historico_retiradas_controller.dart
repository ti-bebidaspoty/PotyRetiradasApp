import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/historico_retirada_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/arquivo_service.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/relatorio_retiradas_pdf_service.dart';
import 'package:potyretiradasapp/data/services/retirada_mensal_service.dart';

class HistoricoRetiradasController extends GetxController {
  final _retiradaService = RetiradaMensalService();
  final _relatorioPdfService = RelatorioRetiradasPdfService();
  final _arquivoService = ArquivoService();

  final carregando = false.obs;
  final gerandoPdf = false.obs;
  final periodoSelecionado = Rxn<DateTimeRange>();
  bool _buscandoHistorico = false;

  String formatarDia(DateTime data) =>
      '${data.day.toString().padLeft(2, '0')}/'
          '${data.month.toString().padLeft(2, '0')}/${data.year}';

  String get referenciaRelatorio {
    final periodo = periodoSelecionado.value;
    return periodo == null
        ? anoMesFormatado
        : '${formatarDia(periodo.start)} a ${formatarDia(periodo.end)}';
  }

  Future<void> selecionarPeriodo(DateTimeRange periodo) async {
    if (carregando.value || gerandoPdf.value) return;
    periodoSelecionado.value = periodo;
    await buscar();
  }

  Future<void> buscarMensal() async {
    if (carregando.value || gerandoPdf.value) return;
    periodoSelecionado.value = null;
    await buscar();
  }

  Map<DateTime, List<ProdutoResumoHistoricoModel>> get resumoDiario =>
      _agruparPorDia(retiradasFiltradas);

  Map<DateTime, List<ProdutoResumoHistoricoModel>> _agruparPorDia(
      Iterable<HistoricoRetiradaModel> lista,
      ) {
    final dias = <DateTime, Map<String, ProdutoResumoHistoricoModel>>{};
    for (final retirada in lista) {
      final data = retirada.dataHora;
      if (data == null) continue; // Validação realizada na consulta.
      final dia = DateTime(data.year, data.month, data.day);
      final produtos = dias.putIfAbsent(dia, () => {});
      for (final produto in retirada.produtos) {
        final anterior = produtos[produto.produtoId];
        produtos[produto.produtoId] = ProdutoResumoHistoricoModel(
          produtoId: produto.produtoId,
          produtoDescricao: produto.produtoDescricao ?? anterior?.produtoDescricao,
          quantidadeTotal: (anterior?.quantidadeTotal ?? 0) + produto.quantidade,
        );
      }
    }
    final datas = dias.keys.toList()..sort();
    return {
      for (final dia in datas)
        dia: dias[dia]!.values.toList()
          ..sort((a, b) => (a.produtoDescricao ?? a.produtoId)
              .compareTo(b.produtoDescricao ?? b.produtoId)),
    };
  }

  final anoMesController = TextEditingController();
  final pesquisaController = TextEditingController();

  final retiradas = <HistoricoRetiradaModel>[].obs;
  final termoPesquisa = ''.obs;

  final paginaAtual = 1.obs;
  static const int itensPorPagina = 10;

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

    if (unidadeIdLogada.value > 0) {
      lista = lista
          .where(
            (retirada) => retirada.unidadeId == unidadeIdLogada.value,
      )
          .toList();
    } else {
      lista = [];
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

  int get totalRetiradasFiltradas {
    return retiradasFiltradas.length;
  }

  int get totalPaginas {
    final total = totalRetiradasFiltradas;

    if (total == 0) {
      return 1;
    }

    return (total / itensPorPagina).ceil();
  }

  List<HistoricoRetiradaModel> get retiradasPaginadas {
    final lista = retiradasFiltradas;

    if (lista.isEmpty) {
      return [];
    }

    var pagina = paginaAtual.value;

    if (pagina < 1) {
      pagina = 1;
    }

    if (pagina > totalPaginas) {
      pagina = totalPaginas;
    }

    final inicio = (pagina - 1) * itensPorPagina;
    final fimCalculado = inicio + itensPorPagina;
    final fim = fimCalculado > lista.length ? lista.length : fimCalculado;

    if (inicio >= lista.length) {
      return [];
    }

    return lista.sublist(inicio, fim);
  }

  int get indiceInicialPagina {
    if (totalRetiradasFiltradas == 0) {
      return 0;
    }

    return ((paginaAtual.value - 1) * itensPorPagina) + 1;
  }

  int get indiceFinalPagina {
    final fim = paginaAtual.value * itensPorPagina;

    if (fim > totalRetiradasFiltradas) {
      return totalRetiradasFiltradas;
    }

    return fim;
  }

  bool get possuiPaginaAnterior {
    return paginaAtual.value > 1;
  }

  bool get possuiProximaPagina {
    return paginaAtual.value < totalPaginas;
  }

  void irParaPagina(int pagina) {
    if (pagina < 1 || pagina > totalPaginas) {
      return;
    }

    paginaAtual.value = pagina;
  }

  void paginaAnterior() {
    if (!possuiPaginaAnterior) {
      return;
    }

    paginaAtual.value--;
  }

  void proximaPagina() {
    if (!possuiProximaPagina) {
      return;
    }

    paginaAtual.value++;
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
          (a, b) => (a.produtoDescricao ?? a.produtoId).compareTo(
        b.produtoDescricao ?? b.produtoId,
      ),
    );

    return lista;
  }

  List<ProdutoResumoHistoricoModel> get resumoProdutosRelatorio {
    final acumulado = <String, ProdutoResumoHistoricoModel>{};

    for (final retirada in retiradas) {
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
          (a, b) => (a.produtoDescricao ?? a.produtoId).compareTo(
        b.produtoDescricao ?? b.produtoId,
      ),
    );

    return lista;
  }

  int unidadesPorPacote(String? produtoDescricao) {
    final descricao = (produtoDescricao ?? '').trim().toLowerCase();

    // Regra informada:
    // cerveja = pacote com 12 unidades.
    if (descricao.contains('cerveja')) {
      return 12;
    }

    // Regra padrão para os demais produtos:
    // pacote com 6 unidades.
    return 6;
  }

  int calcularQuantidadeUnidades({
    required String? produtoDescricao,
    required int quantidadePacotes,
  }) {
    final quantidadePorPacote = unidadesPorPacote(produtoDescricao);

    return quantidadePacotes * quantidadePorPacote;
  }

  int get quantidadeTotalMes {
    return resumoProdutos.fold<int>(
      0,
          (total, produto) => total + produto.quantidadeTotal,
    );
  }

  int get quantidadeTotalUnidadesMes {
    return resumoProdutos.fold<int>(
      0,
          (total, produto) {
        return total +
            calcularQuantidadeUnidades(
              produtoDescricao: produto.produtoDescricao,
              quantidadePacotes: produto.quantidadeTotal,
            );
      },
    );
  }

  int quantidadeTotalUnidadesRetirada(
      HistoricoRetiradaModel retirada,
      ) {
    var total = 0;

    for (final produto in retirada.produtos) {
      total += calcularQuantidadeUnidades(
        produtoDescricao: produto.produtoDescricao,
        quantidadePacotes: produto.quantidade,
      );
    }

    return total;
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

  Future<void> buscar() async {
    if (gerandoPdf.value || _buscandoHistorico) return;
    final periodo = periodoSelecionado.value;
    final anoMes = anoMesController.text.trim();

    if (periodo == null && !_anoMesValido(anoMes)) {
      _mostrarAviso(
        'Informe o Ano/Mês no formato AAAAMM. Exemplo: 202606.',
      );
      return;
    }

    _buscandoHistorico = true;
    carregando.value = true;

    try {
      if (unidadeIdLogada.value <= 0) {
        await carregarPermissao();
      }

      final result = periodo == null
          ? await _retiradaService.listarPorAnoMes(anoMes: anoMes)
          : await _retiradaService.listarPorPeriodo(
        dataInicial: periodo.start,
        dataFinal: periodo.end,
      );

      if (result is Success<List<HistoricoRetiradaModel>>) {
        if (unidadeIdLogada.value <= 0) {
          retiradas.clear();
          paginaAtual.value = 1;
          return;
        }

        retiradas.value = result.data
            .where(
              (retirada) => retirada.unidadeId == unidadeIdLogada.value,
        )
            .toList();

        if (periodo != null && retiradas.any((r) => r.dataHora == null)) {
          retiradas.clear();
          _mostrarErro('A API retornou retiradas sem data válida.');
        }
        paginaAtual.value = 1;
        return;
      }

      if (result is Failure<List<HistoricoRetiradaModel>>) {
        retiradas.clear();
        paginaAtual.value = 1;
        _mostrarErro(result.errorMessage);
        return;
      }

      retiradas.clear();
      paginaAtual.value = 1;
    } catch (_) {
      retiradas.clear();
      paginaAtual.value = 1;
      _mostrarErro('Erro inesperado ao buscar histórico.');
    } finally {
      _buscandoHistorico = false;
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

  String get nomeArquivoRelatorio {
    final periodo = periodoSelecionado.value;
    if (periodo != null) {
      final inicio = formatarDia(periodo.start).replaceAll('/', '-');
      final fim = formatarDia(periodo.end).replaceAll('/', '-');
      return 'relatorio_retiradas_${inicio}_a_$fim';
    }
    final anoMes = anoMesController.text.trim();

    if (anoMes.length != 6) {
      return 'relatorio_retiradas';
    }

    final ano = anoMes.substring(0, 4);
    final mes = anoMes.substring(4, 6);

    return 'relatorio_retiradas_${mes}_$ano';
  }

  Future<void> gerarRelatorioMensalPdf() async {
    if (gerandoPdf.value || carregando.value) {
      return;
    }

    final periodo = periodoSelecionado.value;
    final anoMes = anoMesController.text.trim();

    if (periodo == null && !_anoMesValido(anoMes)) {
      _mostrarAviso(
        'Informe o Ano/Mês no formato AAAAMM. Exemplo: 202606.',
      );
      return;
    }

    final produtos = resumoProdutosRelatorio;

    if (produtos.isEmpty) {
      _mostrarAviso(
        'Não existem retiradas para gerar o relatório do período selecionado.',
      );
      return;
    }

    gerandoPdf.value = true;

    try {
      final unidadeDescricao = retiradas.isNotEmpty
          ? (retiradas.first.unidadeDescricao ??
          'Unidade ${unidadeIdLogada.value}')
          : 'Unidade ${unidadeIdLogada.value}';

      final bytes = await _relatorioPdfService.gerarRelatorioMensal(
        anoMes: anoMes,
        anoMesFormatado: anoMesFormatado,
        unidadeDescricao: unidadeDescricao,
        produtos: produtos,
        unidadesPorPacote: unidadesPorPacote,
        periodoFormatado: periodo == null ? null : referenciaRelatorio,
        produtosPorDia: periodo == null ? null : _agruparPorDia(retiradas),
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

      _mostrarErro('Não foi possível salvar o relatório de retiradas.');
    } finally {
      gerandoPdf.value = false;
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
}
