import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/colaborador_model.dart';
import 'package:potyretiradasapp/data/models/produto_configurado_mes_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/models/retirada_mensal_model.dart';
import 'package:potyretiradasapp/data/models/tipo_model.dart';
import 'package:potyretiradasapp/data/models/unidade_model.dart';

import 'package:potyretiradasapp/data/services/colaborador_service.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/retirada_mensal_service.dart';
import 'package:potyretiradasapp/data/services/tipo_service.dart';
import 'package:potyretiradasapp/data/services/unidade_service.dart';

class NovaRetiradaController extends GetxController {
  final _retiradaService = RetiradaMensalService();
  final _colaboradorService = ColaboradorService();
  final _unidadeService = UnidadeService();
  final _tipoService = TipoService();

  final carregando = false.obs;
  final salvando = false.obs;

  final anoMesController = TextEditingController();
  final retiradoPorController = TextEditingController();
  final pesquisaColaboradorController = TextEditingController();
  final pesquisaProdutoController = TextEditingController();

  final termoPesquisaColaborador = ''.obs;
  final termoPesquisaProduto = ''.obs;

  final usuarioId = ''.obs;
  final operador = ''.obs;
  final unidadeId = 0.obs;
  final unidadeDescricao = ''.obs;

  final colaboradorSelecionado = Rxn<ColaboradorModel>();

  final colaboradores = <ColaboradorModel>[].obs;
  final tipos = <TipoModel>[].obs;
  final produtosConfigurados = <ProdutoConfiguradoMesModel>[].obs;
  final quantidades = <String, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    anoMesController.text = _anoMesAtual();
    carregarDadosIniciais();
  }

  @override
  void onClose() {
    anoMesController.dispose();
    retiradoPorController.dispose();
    pesquisaColaboradorController.dispose();
    pesquisaProdutoController.dispose();
    super.onClose();
  }

  Future<void> carregarDadosIniciais() async {
    carregando.value = true;

    try {
      final usuarioIdPrefs = await Prefs.getString('usuarioId');
      final nomePrefs = await Prefs.getString('nome');
      final loginPrefs = await Prefs.getString('login');
      final unidadePrefs = await Prefs.getInt('unidadeId');

      usuarioId.value = usuarioIdPrefs ?? '';
      operador.value =
      nomePrefs?.isNotEmpty == true ? nomePrefs! : loginPrefs ?? '';
      unidadeId.value = unidadePrefs ?? 0;

      await carregarUnidadeLogada();

      await Future.wait([
        carregarTipos(),
        carregarColaboradores(),
        carregarProdutosConfigurados(),
      ]);
    } finally {
      carregando.value = false;
    }
  }

  Future<void> carregarTipos() async {
    final result = await _tipoService.listarTipos();

    if (result is Success<List<TipoModel>>) {
      tipos.value = result.data;
    }

    if (result is Failure<List<TipoModel>>) {
      _mostrarErro(result.errorMessage);
    }
  }

  Future<void> carregarColaboradores() async {
    final result = await _colaboradorService.listarColaboradores();

    if (result is Success<List<ColaboradorModel>>) {
      final unidadeUsuarioLogado = unidadeId.value;

      colaboradores.value = result.data
          .where((colaborador) {
        final colaboradorAtivo = colaborador.status;
        final mesmaUnidade = colaborador.unidadeId == unidadeUsuarioLogado;

        return colaboradorAtivo && mesmaUnidade;
      })
          .toList();

      colaboradores.sort(
            (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
      );
    }

    if (result is Failure<List<ColaboradorModel>>) {
      _mostrarErro(result.errorMessage);
    }
  }

  Future<void> carregarProdutosConfigurados() async {
    final anoMes = anoMesController.text.trim();

    if (!_anoMesValido(anoMes)) {
      return;
    }

    if (unidadeId.value <= 0) {
      return;
    }

    final result = await _retiradaService.listarProdutosConfigurados(
      anoMes: anoMes,
      unidadeId: unidadeId.value,
    );

    if (result is Success<List<ProdutoConfiguradoMesModel>>) {
      produtosConfigurados.value = result.data;
      quantidades.clear();

      for (final produto in result.data) {
        quantidades[produto.produtoId] = 0;
      }
    }

    if (result is Failure<List<ProdutoConfiguradoMesModel>>) {
      _mostrarErro(result.errorMessage);
    }
  }

  List<ProdutoConfiguradoMesModel> get produtosConfiguradosFiltrados {
    final termo = termoPesquisaProduto.value.trim().toLowerCase();

    if (termo.isEmpty) {
      return produtosConfigurados.toList();
    }

    return produtosConfigurados.where((produto) {
      return produto.produtoDescricao
          .toLowerCase()
          .contains(termo);
    }).toList();
  }

  void pesquisarProdutos(String value) {
    termoPesquisaProduto.value = value;
  }

  void limparPesquisaProduto() {
    pesquisaProdutoController.clear();
    termoPesquisaProduto.value = '';
  }

  Future<void> carregarUnidadeLogada() async {
    if (unidadeId.value <= 0) {
      unidadeDescricao.value = '';
      return;
    }

    final result = await _unidadeService.buscarPorId(unidadeId.value);

    if (result is Success<UnidadeModel>) {
      unidadeDescricao.value = result.data.descricao;
    }

    if (result is Failure<UnidadeModel>) {
      unidadeDescricao.value = 'Unidade ${unidadeId.value}';
    }
  }

  List<ColaboradorModel> pesquisarColaboradores(String termo) {
    final pesquisa = termo.trim().toLowerCase();

    if (pesquisa.isEmpty) {
      return colaboradores.take(50).toList();
    }

    return colaboradores
        .where((colaborador) {
      return colaborador.nome.toLowerCase().contains(pesquisa) ||
          colaborador.colaboradorId.toLowerCase().contains(pesquisa) ||
          colaborador.codigoAlternativo.toString().contains(pesquisa) ||
          (colaborador.tipoDescricao ?? '').toLowerCase().contains(pesquisa);
    })
        .take(50)
        .toList();
  }

  Future<void> abrirPesquisaColaborador() async {
    pesquisaColaboradorController.clear();
    termoPesquisaColaborador.value = '';

    const verdePoty = Color(0xFF1B8F3A);
    const corTextoPrincipal = Color(0xFF1F2937);

    await Get.dialog<void>(
      Builder(
        builder: (context) {
          final media = MediaQuery.of(context);

          final alturaDisponivel = media.size.height -
              media.viewInsets.bottom -
              media.padding.top -
              media.padding.bottom -
              32;

          return SafeArea(
            child: Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              backgroundColor: Colors.transparent,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: alturaDisponivel,
                  maxWidth: 520,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Material(
                    color: const Color(0xFFF6F7F9),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
                          color: Colors.white,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: verdePoty.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.badge_rounded,
                                  color: verdePoty,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Selecionar colaborador',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                        color: corTextoPrincipal,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Pesquise por nome, código ou tipo',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => Get.back(),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                          child: Obx(
                                () => TextField(
                                  controller: pesquisaColaboradorController,
                                  autofocus: true,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  textCapitalization: TextCapitalization.none,
                                  keyboardType: TextInputType.text,
                                  onChanged: (value) {
                                    termoPesquisaColaborador.value = value;
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Digite para pesquisar...',
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      color: verdePoty,
                                    ),
                                    suffixIcon: termoPesquisaColaborador.value.isEmpty
                                        ? null
                                        : IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () {
                                        pesquisaColaboradorController.clear();
                                        termoPesquisaColaborador.value = '';
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 14,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                )
                          ),
                        ),
                        Expanded(
                          child: Obx(() {
                            final termo = termoPesquisaColaborador.value;
                            final lista = pesquisarColaboradores(termo);
                            final colaboradorAtual =
                                colaboradorSelecionado.value;

                            if (lista.isEmpty) {
                              return SingleChildScrollView(
                                padding: const EdgeInsets.all(20),
                                physics: const BouncingScrollPhysics(),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: alturaDisponivel * 0.38,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.search_off_rounded,
                                        size: 46,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'Nenhum colaborador encontrado',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: corTextoPrincipal,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Tente pesquisar por outro nome, código ou tipo.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            return Column(
                              children: [
                                Padding(
                                  padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 8),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '${lista.length} colaborador(es) encontrado(s)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ListView.separated(
                                    padding:
                                    const EdgeInsets.fromLTRB(12, 0, 12, 12),
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: lista.length,
                                    separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final colaborador = lista[index];

                                      final selecionado =
                                          colaboradorAtual?.colaboradorId ==
                                              colaborador.colaboradorId;

                                      final tipo = _buscarTipoPorId(
                                        colaborador.tipoId,
                                      );

                                      final limiteTexto = tipo == null
                                          ? 'Limite: não encontrado'
                                          : 'Limite: ${tipo.quantidadeRetirada}';

                                      return Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () {
                                            selecionarColaborador(colaborador);
                                            Get.back();
                                          },
                                          borderRadius:
                                          BorderRadius.circular(16),
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                              BorderRadius.circular(16),
                                              border: Border.all(
                                                color: selecionado
                                                    ? verdePoty
                                                    : Colors.transparent,
                                                width: 1.3,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.025),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 5),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                              children: [
                                                CircleAvatar(
                                                  radius: 21,
                                                  backgroundColor: selecionado
                                                      ? verdePoty
                                                      .withOpacity(0.12)
                                                      : const Color(0xFFF3F4F6),
                                                  child: Icon(
                                                    selecionado
                                                        ? Icons.check_rounded
                                                        : Icons.person_rounded,
                                                    color: selecionado
                                                        ? verdePoty
                                                        : Colors.grey.shade500,
                                                    size: 22,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    mainAxisSize:
                                                    MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        colaborador.nome,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 14.5,
                                                          fontWeight:
                                                          FontWeight.w900,
                                                          color: selecionado
                                                              ? verdePoty
                                                              : corTextoPrincipal,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 6),
                                                      Wrap(
                                                        spacing: 6,
                                                        runSpacing: 5,
                                                        children: [
                                                          _TagColaborador(
                                                            texto:
                                                            'Cód: ${colaborador.codigoAlternativo ?? '-'}',
                                                          ),
                                                          _TagColaborador(
                                                            texto: colaborador
                                                                .tipoDescricao ??
                                                                'Sem tipo',
                                                          ),
                                                          _TagColaborador(
                                                            texto: limiteTexto,
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                Icon(
                                                  Icons.chevron_right_rounded,
                                                  size: 22,
                                                  color: selecionado
                                                      ? verdePoty
                                                      : Colors.grey.shade400,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void selecionarColaborador(ColaboradorModel colaborador) {
    colaboradorSelecionado.value = colaborador;

    if (quantidadeTotal > 0) {
      final tipo = _buscarTipoPorId(colaborador.tipoId);

      if (tipo != null && tipo.quantidadeRetirada > 0) {
        if (quantidadeTotal > tipo.quantidadeRetirada) {
          _mostrarAviso(
            'A quantidade atual passa do limite do tipo ${tipo.descricao}. Ajuste os itens antes de salvar.',
          );
        }
      }
    }
  }

  TipoModel? get tipoColaboradorSelecionado {
    final colaborador = colaboradorSelecionado.value;

    if (colaborador == null) {
      return null;
    }

    return _buscarTipoPorId(colaborador.tipoId);
  }

  TipoModel? _buscarTipoPorId(String tipoId) {
    final id = tipoId.trim().toLowerCase();

    if (id.isEmpty) {
      return null;
    }

    for (final tipo in tipos) {
      if (tipo.tipoId.trim().toLowerCase() == id) {
        return tipo;
      }
    }

    return null;
  }

  int get limiteRetiradaColaborador {
    final tipo = tipoColaboradorSelecionado;

    if (tipo == null) {
      return 0;
    }

    return tipo.quantidadeRetirada;
  }

  int get quantidadeRestanteColaborador {
    final restante = limiteRetiradaColaborador - quantidadeTotal;

    if (restante < 0) {
      return 0;
    }

    return restante;
  }

  int quantidadeProduto(String produtoId) {
    return quantidades[produtoId] ?? 0;
  }

  int get quantidadeTotal {
    return quantidades.values.fold<int>(
      0,
          (total, quantidade) => total + quantidade,
    );
  }

  List<ProdutoRetiradaRequestModel> get produtosSelecionados {
    return quantidades.entries
        .where((entry) => entry.value > 0)
        .map(
          (entry) => ProdutoRetiradaRequestModel(
        produtoId: entry.key,
        quantidade: entry.value,
      ),
    )
        .toList();
  }

  bool _validarLimiteColaboradorParaAdicionar() {
    final colaborador = colaboradorSelecionado.value;

    if (colaborador == null) {
      _mostrarAviso('Selecione o colaborador antes de adicionar produtos.');
      return false;
    }

    final tipo = tipoColaboradorSelecionado;

    if (tipo == null) {
      _mostrarAviso(
        'Tipo do colaborador não encontrado. Verifique o cadastro do colaborador.',
      );
      return false;
    }

    if (tipo.quantidadeRetirada <= 0) {
      _mostrarAviso(
        'O tipo ${tipo.descricao} não possui quantidade de retirada configurada.',
      );
      return false;
    }

    if (quantidadeTotal >= tipo.quantidadeRetirada) {
      _mostrarAviso(
        'Limite atingido para este colaborador. Tipo ${tipo.descricao}: máximo de ${tipo.quantidadeRetirada} item(ns).',
      );
      return false;
    }

    return true;
  }

  void incrementarProduto(ProdutoConfiguradoMesModel produto) {
    if (!_validarLimiteColaboradorParaAdicionar()) {
      return;
    }

    final atual = quantidadeProduto(produto.produtoId);

    if (atual >= produto.maximo) {
      _mostrarAviso(
        'Quantidade máxima para ${produto.produtoDescricao}: ${produto.maximo}.',
      );
      return;
    }

    quantidades[produto.produtoId] = atual + 1;
    quantidades.refresh();
  }

  void decrementarProduto(ProdutoConfiguradoMesModel produto) {
    final atual = quantidadeProduto(produto.produtoId);

    if (atual <= 0) {
      return;
    }

    quantidades[produto.produtoId] = atual - 1;
    quantidades.refresh();
  }

  void alterarQuantidadeProduto(
      ProdutoConfiguradoMesModel produto,
      String value,
      ) {
    final quantidadeDigitada = int.tryParse(value.trim()) ?? 0;

    if (quantidadeDigitada < 0) {
      quantidades[produto.produtoId] = 0;
      quantidades.refresh();
      return;
    }

    final atualProduto = quantidadeProduto(produto.produtoId);
    final totalSemProduto = quantidadeTotal - atualProduto;

    final tipo = tipoColaboradorSelecionado;

    if (tipo == null) {
      _mostrarAviso(
        'Tipo do colaborador não encontrado. Verifique o cadastro do colaborador.',
      );
      quantidades[produto.produtoId] = 0;
      quantidades.refresh();
      return;
    }

    if (tipo.quantidadeRetirada <= 0) {
      _mostrarAviso(
        'O tipo ${tipo.descricao} não possui quantidade de retirada configurada.',
      );
      quantidades[produto.produtoId] = 0;
      quantidades.refresh();
      return;
    }

    var quantidadeFinal = quantidadeDigitada;

    if (quantidadeFinal > produto.maximo) {
      quantidadeFinal = produto.maximo;

      _mostrarAviso(
        'Quantidade máxima para ${produto.produtoDescricao}: ${produto.maximo}.',
      );
    }

    final limiteDisponivelPeloTipo = tipo.quantidadeRetirada - totalSemProduto;

    if (quantidadeFinal > limiteDisponivelPeloTipo) {
      quantidadeFinal = limiteDisponivelPeloTipo < 0 ? 0 : limiteDisponivelPeloTipo;

      _mostrarAviso(
        'Este colaborador pode retirar no máximo ${tipo.quantidadeRetirada} item(ns), conforme o tipo ${tipo.descricao}.',
      );
    }

    quantidades[produto.produtoId] = quantidadeFinal;
    quantidades.refresh();
  }

  Future<void> abrirLeitorProduto() async {
    final leitorController = TextEditingController();
    final focusNode = FocusNode();

    final codigoLido = ''.obs;
    final produtoBipado = Rxn<ProdutoConfiguradoMesModel>();
    final quantidadeSelecionada = 0.obs;

    const verdePoty = Color(0xFF1B8F3A);
    const corTextoPrincipal = Color(0xFF1F2937);

    void definirQuantidadeTemporaria(
        ProdutoConfiguradoMesModel produto,
        int quantidade, {
          bool mostrarAviso = true,
        }) {
      var quantidadeFinal = quantidade;

      if (quantidadeFinal < 0) {
        quantidadeFinal = 0;
      }

      final atualProduto = quantidadeProduto(produto.produtoId);
      final totalSemProduto = quantidadeTotal - atualProduto;

      final tipo = tipoColaboradorSelecionado;

      if (tipo == null) {
        if (mostrarAviso) {
          _mostrarAviso(
            'Tipo do colaborador não encontrado. Verifique o cadastro do colaborador.',
          );
        }

        quantidadeSelecionada.value = 0;
        return;
      }

      if (tipo.quantidadeRetirada <= 0) {
        if (mostrarAviso) {
          _mostrarAviso(
            'O tipo ${tipo.descricao} não possui quantidade de retirada configurada.',
          );
        }

        quantidadeSelecionada.value = 0;
        return;
      }

      if (quantidadeFinal > produto.maximo) {
        quantidadeFinal = produto.maximo;

        if (mostrarAviso) {
          _mostrarAviso(
            'Quantidade máxima para ${produto.produtoDescricao}: ${produto.maximo}.',
          );
        }
      }

      final limiteDisponivelPeloTipo = tipo.quantidadeRetirada - totalSemProduto;

      if (quantidadeFinal > limiteDisponivelPeloTipo) {
        quantidadeFinal =
        limiteDisponivelPeloTipo < 0 ? 0 : limiteDisponivelPeloTipo;

        if (mostrarAviso) {
          _mostrarAviso(
            'Este colaborador pode retirar no máximo ${tipo.quantidadeRetirada} item(ns), conforme o tipo ${tipo.descricao}.',
          );
        }
      }

      quantidadeSelecionada.value = quantidadeFinal;
    }

    void localizarProduto(String value) {
      final codigo = value.trim();

      codigoLido.value = codigo;

      if (codigo.isEmpty) {
        produtoBipado.value = null;
        quantidadeSelecionada.value = 0;
        return;
      }

      final produto = _buscarProdutoPorCodigo(codigo);

      produtoBipado.value = produto;

      if (produto == null) {
        quantidadeSelecionada.value = 0;
        return;
      }

      final quantidadeAtual = quantidadeProduto(produto.produtoId);

      definirQuantidadeTemporaria(
        produto,
        quantidadeAtual + 1,
        mostrarAviso: false,
      );
    }

    await Get.dialog<void>(
      Builder(
        builder: (context) {
          final media = MediaQuery.of(context);

          final alturaDisponivel = (media.size.height -
              media.viewInsets.bottom -
              media.padding.top -
              media.padding.bottom -
              24)
              .clamp(300.0, media.size.height)
              .toDouble();

          return SafeArea(
            child: Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              backgroundColor: Colors.transparent,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: alturaDisponivel,
                  maxWidth: 520,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Material(
                    color: const Color(0xFFF6F7F9),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
                          color: Colors.white,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: verdePoty.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.qr_code_scanner_rounded,
                                  color: verdePoty,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Bipar produto',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                        color: corTextoPrincipal,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Confira e ajuste a quantidade antes de aplicar',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => Get.back(),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                          child: Obx(
                                () => TextField(
                              controller: leitorController,
                              focusNode: focusNode,
                              autofocus: true,
                              autocorrect: false,
                              enableSuggestions: false,
                              textCapitalization: TextCapitalization.none,
                              textInputAction: TextInputAction.done,
                              onChanged: localizarProduto,
                              onSubmitted: (value) {
                                localizarProduto(value);
                                focusNode.requestFocus();
                              },
                              decoration: InputDecoration(
                                hintText: 'Bipe ou digite o código...',
                                prefixIcon: const Icon(
                                  Icons.qr_code_2_rounded,
                                  color: verdePoty,
                                ),
                                suffixIcon: codigoLido.value.isEmpty
                                    ? null
                                    : IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    leitorController.clear();
                                    codigoLido.value = '';
                                    produtoBipado.value = null;
                                    quantidadeSelecionada.value = 0;
                                    focusNode.requestFocus();
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ),

                        Expanded(
                          child: Obx(() {
                            final codigo = codigoLido.value;
                            final produto = produtoBipado.value;

                            return SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                children: [
                                  if (codigo.isEmpty)
                                    _CardProdutoBipado(
                                      icon: Icons.qr_code_2_rounded,
                                      iconColor: Colors.grey.shade500,
                                      backgroundColor: Colors.white,
                                      borderColor: Colors.grey.shade100,
                                      titulo: 'Aguardando bipagem',
                                      descricao:
                                      'Bipe o produto para visualizar as informações antes de confirmar.',
                                    )
                                  else if (produto == null)
                                    _CardProdutoBipado(
                                      icon: Icons.warning_amber_rounded,
                                      iconColor: Colors.orange.shade700,
                                      backgroundColor: Colors.orange.shade50,
                                      borderColor: Colors.orange.shade100,
                                      titulo: 'Produto não encontrado',
                                      descricao:
                                      'Este código não está configurado para este mês/unidade.',
                                      detalhe: 'Código: $codigo',
                                    )
                                  else
                                    _CardProdutoEncontrado(
                                      produto: produto,
                                      quantidadeAtual:
                                      quantidadeSelecionada.value,
                                      onDiminuir: () {
                                        definirQuantidadeTemporaria(
                                          produto,
                                          quantidadeSelecionada.value - 1,
                                        );
                                      },
                                      onAdicionar: () {
                                        definirQuantidadeTemporaria(
                                          produto,
                                          quantidadeSelecionada.value + 1,
                                        );
                                      },
                                    ),
                                ],
                              ),
                            );
                          }),
                        ),

                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 12,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: () {
                                    Get.back();
                                  },
                                  style: TextButton.styleFrom(
                                    padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text(
                                    'Cancelar',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Obx(() {
                                  final produto = produtoBipado.value;

                                  return ElevatedButton(
                                    onPressed: produto == null
                                        ? null
                                        : () {
                                      alterarQuantidadeProduto(
                                        produto,
                                        quantidadeSelecionada.value
                                            .toString(),
                                      );

                                      Get.back();

                                      Get.snackbar(
                                        'Quantidade aplicada',
                                        produto.produtoDescricao,
                                        snackPosition:
                                        SnackPosition.BOTTOM,
                                        backgroundColor:
                                        Colors.green.shade100,
                                        colorText: Colors.green.shade900,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: verdePoty,
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor:
                                      Colors.grey.shade300,
                                      disabledForegroundColor:
                                      Colors.grey.shade600,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: const Text(
                                      'Aplicar',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      barrierDismissible: false,
    );

    leitorController.dispose();
    focusNode.dispose();
  }

  ProdutoConfiguradoMesModel? _buscarProdutoPorCodigo(String codigoLido) {
    final codigo = codigoLido.trim();

    if (codigo.isEmpty) {
      return null;
    }

    for (final produto in produtosConfigurados) {
      final codigoBarras = produto.codigoBarras?.trim();

      if (produto.produtoId.toLowerCase() == codigo.toLowerCase() ||
          codigoBarras == codigo) {
        return produto;
      }
    }

    return null;
  }

  void processarProdutoBipado(String codigoLido) {
    final produtoEncontrado = _buscarProdutoPorCodigo(codigoLido);

    if (produtoEncontrado == null) {
      _mostrarAviso('Produto não configurado para este mês/unidade.');
      return;
    }

    incrementarProduto(produtoEncontrado);
  }

  Future<void> salvar() async {
    final anoMes = anoMesController.text.trim();

    if (!_anoMesValido(anoMes)) {
      _mostrarAviso(
        'Informe o Ano/Mês no formato AAAAMM. Exemplo: 202606.',
      );
      return;
    }

    if (unidadeId.value <= 0) {
      _mostrarAviso(
        'Unidade do usuário logado não encontrada.',
      );
      return;
    }

    if (usuarioId.value.isEmpty) {
      _mostrarAviso(
        'Usuário logado não encontrado.',
      );
      return;
    }

    final colaborador = colaboradorSelecionado.value;

    if (colaborador == null) {
      _mostrarAviso(
        'Selecione o colaborador.',
      );
      return;
    }

    final tipo = tipoColaboradorSelecionado;

    if (tipo == null) {
      _mostrarAviso(
        'Tipo do colaborador não encontrado. '
            'Verifique o cadastro do colaborador.',
      );
      return;
    }

    if (tipo.quantidadeRetirada <= 0) {
      _mostrarAviso(
        'O tipo ${tipo.descricao} não possui '
            'quantidade de retirada configurada.',
      );
      return;
    }

    if (produtosSelecionados.isEmpty) {
      _mostrarAviso(
        'Informe ao menos um produto para retirada.',
      );
      return;
    }

    if (quantidadeTotal > tipo.quantidadeRetirada) {
      _mostrarAviso(
        'Este colaborador pode retirar no máximo '
            '${tipo.quantidadeRetirada} item(ns), '
            'conforme o tipo ${tipo.descricao}.',
      );
      return;
    }

    for (final produto in produtosConfigurados) {
      final quantidade =
      quantidadeProduto(produto.produtoId);

      if (quantidade > 0 &&
          quantidade < produto.minimo) {
        _mostrarAviso(
          'O produto ${produto.produtoDescricao} '
              'precisa ter no mínimo ${produto.minimo}.',
        );
        return;
      }

      if (quantidade > produto.maximo) {
        _mostrarAviso(
          'O produto ${produto.produtoDescricao} '
              'permite no máximo ${produto.maximo}.',
        );
        return;
      }
    }

    final model = CriarRetiradaMensalModel(
      anoMes: anoMes,
      unidadeId: unidadeId.value,
      colaboradorId: colaborador.colaboradorId,
      usuarioId: usuarioId.value,
      operador: operador.value,
      retiradoPor:
      retiradoPorController.text.trim().isEmpty
          ? null
          : retiradoPorController.text.trim(),
      produtos: produtosSelecionados,
    );

    salvando.value = true;

    try {
      final result = await _retiradaService.criar(model);

      if (result is Success<RetiradaMensalModel>) {
        await _fecharSnackbarAntesDeVoltar();

        Get.back();

        Get.snackbar(
          'Sucesso',
          'Retirada registrada com sucesso.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
        );

        return;
      }

      if (result is Failure<RetiradaMensalModel>) {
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

  Future<void> atualizarProdutosPorAnoMes() async {
    final anoMes = anoMesController.text.trim();

    if (!_anoMesValido(anoMes)) {
      _mostrarAviso('Ano/Mês inválido. Use o formato AAAAMM.');
      return;
    }

    carregando.value = true;

    try {
      await carregarProdutosConfigurados();
    } finally {
      carregando.value = false;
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

class _TagColaborador extends StatelessWidget {
  final String texto;

  const _TagColaborador({
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: Get.width * 0.55,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          texto,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade600,
          ),
        ),
      ),
    );
  }
}

class _CardProdutoBipado extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;
  final String titulo;
  final String descricao;
  final String? detalhe;

  const _CardProdutoBipado({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.titulo,
    required this.descricao,
    this.detalhe,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 36,
          ),
          const SizedBox(height: 10),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            descricao,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          if (detalhe != null) ...[
            const SizedBox(height: 8),
            Text(
              detalhe!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardProdutoEncontrado extends StatelessWidget {
  final ProdutoConfiguradoMesModel produto;
  final int quantidadeAtual;
  final VoidCallback onDiminuir;
  final VoidCallback onAdicionar;

  const _CardProdutoEncontrado({
    required this.produto,
    required this.quantidadeAtual,
    required this.onDiminuir,
    required this.onAdicionar,
  });

  @override
  Widget build(BuildContext context) {
    const verdePoty = Color(0xFF1B8F3A);
    const corTextoPrincipal = Color(0xFF1F2937);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: verdePoty.withOpacity(0.18),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: verdePoty.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: verdePoty.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: produto.imagem != null && produto.imagem!.isNotEmpty
                      ? Image.network(
                    produto.imagem!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.local_drink_rounded,
                      color: verdePoty,
                      size: 28,
                    ),
                  )
                      : const Icon(
                    Icons.local_drink_rounded,
                    color: verdePoty,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Produto encontrado',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: verdePoty,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      produto.produtoDescricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: corTextoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _TagColaborador(
                          texto: 'Cód: ${produto.produtoId}',
                        ),
                        _TagColaborador(
                          texto: 'Limite: ${produto.minimo}-${produto.maximo}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Quantidade',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: corTextoPrincipal,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CounterButtonBipagem(
                        icon: Icons.remove_rounded,
                        onPressed: quantidadeAtual > 0 ? onDiminuir : null,
                      ),
                      SizedBox(
                        width: 34,
                        child: Text(
                          quantidadeAtual.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: verdePoty,
                          ),
                        ),
                      ),
                      _CounterButtonBipagem(
                        icon: Icons.add_rounded,
                        onPressed: onAdicionar,
                        isPrimary: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterButtonBipagem extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isPrimary;

  const _CounterButtonBipagem({
    required this.icon,
    required this.onPressed,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: 20,
      visualDensity: VisualDensity.compact,
      color: isPrimary ? const Color(0xFF1B8F3A) : Colors.grey.shade600,
      disabledColor: Colors.grey.shade300,
    );
  }
}