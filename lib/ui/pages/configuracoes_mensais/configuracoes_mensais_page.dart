import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:potyretiradasapp/data/models/configuracao_mensal_produto_model.dart';
import 'package:potyretiradasapp/ui/pages/configuracoes_mensais/configuracoes_mensais_controller.dart';

class ConfiguracoesMensaisPage extends StatelessWidget {
  const ConfiguracoesMensaisPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ConfiguracoesMensaisController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: corFundo,
          appBar: AppBar(
            title: kIsWeb
                ? null
                : const Text(
              'Configurações Mensais',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),

            backgroundColor: corFundo,
            foregroundColor: corTextoPrincipal,
            elevation: 0,
            centerTitle: false,

            actions: kIsWeb
                ? null
                : [
              Obx(() {
                final gerando = controller.gerandoPdf.value;
                final possuiDados =
                    controller.configuracoesRelatorio.isNotEmpty;

                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      onPressed: gerando || !possuiDados
                          ? null
                          : controller.gerarRelatorioMensalPdf,
                      icon: gerando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: verdePoty,
                              ),
                            )
                          : Icon(
                              Icons.picture_as_pdf_rounded,
                              color: possuiDados ? verdePoty : Colors.grey,
                            ),
                      tooltip: 'Gerar PDF',
                    ),
                  ),
                );
              }),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    onPressed: controller.listar,
                    icon: const Icon(Icons.refresh_rounded),
                    color: verdePoty,
                    tooltip: 'Atualizar',
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: isDesktop
              ? null
              : Obx(
                () => controller.administradorLogado.value
                ? FloatingActionButton.extended(
              backgroundColor: verdePoty,
              foregroundColor: Colors.white,
              elevation: 4,
              onPressed: controller.novo,
              icon: const Icon(Icons.add),
              label: const Text(
                'Nova Configuração',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            )
                : const SizedBox.shrink(),
          ),
          body: Obx(() {
            if (controller.carregando.value) {
              return const Center(
                child: CircularProgressIndicator(
                  color: verdePoty,
                  strokeWidth: 3,
                ),
              );
            }

            return _ConfiguracoesMensaisContent(
              controller: controller,
              isDesktop: isDesktop,
            );
          }),
        );
      },
    );
  }
}

class _ConfiguracoesMensaisContent extends StatelessWidget {
  final ConfiguracoesMensaisController controller;
  final bool isDesktop;

  const _ConfiguracoesMensaisContent({
    required this.controller,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: ConfiguracoesMensaisPage.verdePoty,
      onRefresh: controller.listar,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 36 : 20,
          vertical: isDesktop ? 30 : 12,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Obx(() {
              final configuracoes = controller.configuracoesFiltradas;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isDesktop) ...[
                    _DesktopTopBar(controller: controller),
                    const SizedBox(height: 28),
                  ],

                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 350,
                          child: Column(
                            children: [
                              _FiltroAnoMesCard(controller: controller),
                              const SizedBox(height: 20),
                              _ResumoConfiguracoesCard(controller: controller),
                              const SizedBox(height: 20),
                              _PesquisaConfiguracoesCard(controller: controller),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _ConfiguracoesPainel(
                            configuracoes: configuracoes,
                            controller: controller,
                            isDesktop: true,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _FiltroAnoMesCard(controller: controller),
                    const SizedBox(height: 20),
                    _ResumoConfiguracoesCard(controller: controller),
                    const SizedBox(height: 20),
                    _PesquisaConfiguracoesCard(controller: controller),
                    const SizedBox(height: 16),
                    _ConfiguracoesPainel(
                      configuracoes: configuracoes,
                      controller: controller,
                      isDesktop: false,
                      mostrarContainer: false,
                    ),
                  ],

                  const SizedBox(height: 100),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  final ConfiguracoesMensaisController controller;

  const _DesktopTopBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configuração Mensal',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: ConfiguracoesMensaisPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: controller.listar,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.refresh_rounded,
                    color: ConfiguracoesMensaisPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: ConfiguracoesMensaisPage.verdePoty,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Obx(() {
          final gerando = controller.gerandoPdf.value;
          final possuiDados = controller.configuracoesRelatorio.isNotEmpty;

          return Tooltip(
            message: possuiDados
                ? 'Gerar relatório PDF do mês selecionado'
                : 'Sem dados para gerar relatório',
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: gerando || !possuiDados
                    ? null
                    : controller.gerarRelatorioMensalPdf,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: gerando || !possuiDados
                          ? Colors.grey.shade200
                          : ConfiguracoesMensaisPage.verdePoty
                              .withOpacity(0.30),
                    ),
                  ),
                  child: Row(
                    children: [
                      gerando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: ConfiguracoesMensaisPage.verdePoty,
                              ),
                            )
                          : Icon(
                              Icons.picture_as_pdf_rounded,
                              color: possuiDados
                                  ? ConfiguracoesMensaisPage.verdePoty
                                  : Colors.grey,
                              size: 20,
                            ),
                      const SizedBox(width: 8),
                      Text(
                        gerando ? 'Salvando...' : 'Gerar PDF',
                        style: TextStyle(
                          color: gerando || !possuiDados
                              ? Colors.grey
                              : ConfiguracoesMensaisPage.verdePoty,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(width: 12),
        Obx(
              () => controller.administradorLogado.value
              ? ElevatedButton.icon(
            onPressed: controller.novo,
            icon: const Icon(Icons.add_task_rounded),
            label: const Text('Nova Configuração'),
            style: ElevatedButton.styleFrom(
              backgroundColor: ConfiguracoesMensaisPage.verdePoty,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w900,
              ),
            ),
          )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _ResumoConfiguracoesCard extends StatelessWidget {
  final ConfiguracoesMensaisController controller;

  const _ResumoConfiguracoesCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.configuracoes.length;
      final filtrados = controller.configuracoesFiltradas.length;
      final produtos = controller.configuracoes
          .map((configuracao) => configuracao.produtoId)
          .toSet()
          .length;
      final limiteMaximoTotal = controller.configuracoes.fold<int>(
        0,
            (total, configuracao) => total + configuracao.maximo,
      );

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              ConfiguracoesMensaisPage.verdePoty,
              ConfiguracoesMensaisPage.verdeEscuro,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: ConfiguracoesMensaisPage.verdePoty.withOpacity(0.22),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.event_note_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Resumo Mensal',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: _ResumoBox(
                    titulo: 'Config.',
                    valor: total.toString(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResumoBox(
                    titulo: 'Produtos',
                    valor: produtos.toString(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _ResumoBox(
              titulo: 'Limite máximo total',
              valor: limiteMaximoTotal.toString(),
            ),
            if (controller.termoPesquisa.value.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '$filtrados resultado(s) filtrado(s)',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _ResumoBox extends StatelessWidget {
  final String titulo;
  final String valor;

  const _ResumoBox({
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          Text(
            titulo,
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _PesquisaConfiguracoesCard extends StatelessWidget {
  final ConfiguracoesMensaisController controller;

  const _PesquisaConfiguracoesCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: controller.pesquisaController,
        onChanged: controller.pesquisar,
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: ConfiguracoesMensaisPage.corTextoPrincipal,
        ),
        decoration: InputDecoration(
          hintText: 'Pesquisar por mês, unidade ou produto...',
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: ConfiguracoesMensaisPage.verdePoty,
          ),
          suffixIcon: Obx(
                () => controller.termoPesquisa.value.isNotEmpty
                ? IconButton(
              onPressed: controller.limparPesquisa,
              icon: const Icon(Icons.close_rounded, size: 20),
            )
                : const SizedBox.shrink(),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _ConfiguracoesPainel extends StatelessWidget {
  final List<ConfiguracaoMensalProdutoModel> configuracoes;
  final ConfiguracoesMensaisController controller;
  final bool isDesktop;
  final bool mostrarContainer;

  const _ConfiguracoesPainel({
    required this.configuracoes,
    required this.controller,
    required this.isDesktop,
    this.mostrarContainer = true,
  });

  @override
  Widget build(BuildContext context) {
    final conteudo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mostrarContainer) ...[
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: ConfiguracoesMensaisPage.verdePoty.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: ConfiguracoesMensaisPage.verdePoty,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${configuracoes.length} configuração(ões) encontrada(s)',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: ConfiguracoesMensaisPage.corTextoPrincipal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        if (configuracoes.isEmpty)
          _EstadoVazio(controller: controller)
        else if (isDesktop)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: configuracoes.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 148,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, index) {
              return _ConfiguracaoCard(
                configuracao: configuracoes[index],
                controller: controller,
              );
            },
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: configuracoes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _ConfiguracaoCard(
                configuracao: configuracoes[index],
                controller: controller,
              );
            },
          ),
      ],
    );

    if (!mostrarContainer) {
      return conteudo;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: conteudo,
    );
  }
}

class _ConfiguracaoCard extends StatelessWidget {
  final ConfiguracaoMensalProdutoModel configuracao;
  final ConfiguracoesMensaisController controller;

  const _ConfiguracaoCard({
    required this.configuracao,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final produto = configuracao.produtoDescricao ?? configuracao.produtoId;
    final unidade = configuracao.unidadeDescricao ?? configuracao.unidadeId.toString();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => controller.abrirDetalhes(configuracao),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: ConfiguracoesMensaisPage.verdePoty.withOpacity(0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.025),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: ConfiguracoesMensaisPage.verdePoty.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.event_note_rounded,
                  color: ConfiguracoesMensaisPage.verdePoty,
                  size: 25,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      produto,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        color: ConfiguracoesMensaisPage.corTextoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${configuracao.anoMesFormatado} • Unidade $unidade',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _LimitBadge(label: 'Mín', value: configuracao.minimo),
                        _LimitBadge(label: 'Máx', value: configuracao.maximo),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Obx(
                    () => controller.administradorLogado.value
                    ? PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: Colors.grey.shade400,
                  ),
                  onSelected: (value) {
                    if (value == 'editar') {
                      controller.editar(configuracao);
                    }
                    if (value == 'excluir') {
                      controller.excluir(configuracao);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'editar',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 20),
                          SizedBox(width: 10),
                          Text('Editar'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'excluir',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: Colors.red,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Excluir',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
                    : Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey.shade400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LimitBadge extends StatelessWidget {
  final String label;
  final int value;

  const _LimitBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  final ConfiguracoesMensaisController controller;

  const _EstadoVazio({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          children: [
            Icon(
              Icons.event_note_rounded,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              controller.termoPesquisa.value.isEmpty
                  ? 'Nenhuma configuração encontrada.'
                  : 'Nenhuma configuração encontrada para a pesquisa.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Filtro Ano/Mês ──────────────────────────────────────────────────────────

class _FiltroAnoMesCard extends StatefulWidget {
  final ConfiguracoesMensaisController controller;

  const _FiltroAnoMesCard({required this.controller});

  @override
  State<_FiltroAnoMesCard> createState() => _FiltroAnoMesCardState();
}

class _FiltroAnoMesCardState extends State<_FiltroAnoMesCard> {
  @override
  Widget build(BuildContext context) {
    final anoMesTexto = _formatarAnoMesTela(
      widget.controller.filtroAnoMesListaController.text,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: _FiltroAnoMesActionField(
        label: 'Ano / Mês',
        value: anoMesTexto,
        placeholder: 'Selecionar mês',
        onTap: () => _abrirSeletorAnoMes(context),
      ),
    );
  }

  Future<void> _abrirSeletorAnoMes(BuildContext context) async {
    final inicial = _obterAnoMesInicial(
      widget.controller.filtroAnoMesListaController.text,
    );

    final selecionado = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ConfigAnoMesPickerBottomSheet(dataInicial: inicial),
    );

    if (selecionado == null) return;

    final mes = selecionado.month.toString().padLeft(2, '0');
    final anoMes = '${selecionado.year}$mes';

    setState(() {
      widget.controller.filtroAnoMesListaController.text = anoMes;
    });

    widget.controller.selecionarFiltroAnoMes(anoMes);
  }

  DateTime _obterAnoMesInicial(String anoMes) {
    final texto = anoMes.trim();
    if (texto.length == 6) {
      final ano = int.tryParse(texto.substring(0, 4));
      final mes = int.tryParse(texto.substring(4, 6));
      if (ano != null && mes != null && mes >= 1 && mes <= 12) {
        return DateTime(ano, mes, 1);
      }
    }
    final agora = DateTime.now();
    return DateTime(agora.year, agora.month, 1);
  }

  String _formatarAnoMesTela(String anoMes) {
    final texto = anoMes.trim();
    if (texto.length != 6) return texto;
    final ano = texto.substring(0, 4);
    final mes = texto.substring(4, 6);
    const meses = {
      '01': 'Janeiro', '02': 'Fevereiro', '03': 'Março',
      '04': 'Abril',   '05': 'Maio',       '06': 'Junho',
      '07': 'Julho',   '08': 'Agosto',     '09': 'Setembro',
      '10': 'Outubro', '11': 'Novembro',   '12': 'Dezembro',
    };
    final mesNome = meses[mes];
    if (mesNome == null) return texto;
    return '$mesNome / $ano';
  }
}

class _FiltroAnoMesActionField extends StatelessWidget {
  final String label;
  final String value;
  final String placeholder;
  final VoidCallback onTap;

  const _FiltroAnoMesActionField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final possuiValor = value.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: ConfiguracoesMensaisPage.verdePoty.withOpacity(0.14),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: ConfiguracoesMensaisPage.verdePoty.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.calendar_month_rounded,
                      size: 21,
                      color: ConfiguracoesMensaisPage.verdePoty,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      possuiValor ? value : placeholder,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: possuiValor
                            ? ConfiguracoesMensaisPage.corTextoPrincipal
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.event_rounded,
                    size: 22,
                    color: ConfiguracoesMensaisPage.verdePoty,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfigAnoMesPickerBottomSheet extends StatefulWidget {
  final DateTime dataInicial;

  const _ConfigAnoMesPickerBottomSheet({required this.dataInicial});

  @override
  State<_ConfigAnoMesPickerBottomSheet> createState() =>
      _ConfigAnoMesPickerBottomSheetState();
}

class _ConfigAnoMesPickerBottomSheetState
    extends State<_ConfigAnoMesPickerBottomSheet> {
  late int anoSelecionado;
  late int mesSelecionado;

  final meses = const [
    'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
    'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
  ];

  @override
  void initState() {
    super.initState();
    anoSelecionado = widget.dataInicial.year;
    mesSelecionado = widget.dataInicial.month;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: ConfiguracoesMensaisPage.verdePoty.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.calendar_month_rounded,
                    color: ConfiguracoesMensaisPage.verdePoty,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Selecionar Ano / Mês',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: ConfiguracoesMensaisPage.corTextoPrincipal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() => anoSelecionado--),
                    icon: const Icon(Icons.chevron_left_rounded),
                    color: ConfiguracoesMensaisPage.verdePoty,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        anoSelecionado.toString(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: ConfiguracoesMensaisPage.corTextoPrincipal,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => anoSelecionado++),
                    icon: const Icon(Icons.chevron_right_rounded),
                    color: ConfiguracoesMensaisPage.verdePoty,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: meses.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final mes = index + 1;
                final selecionado = mes == mesSelecionado;
                return InkWell(
                  onTap: () => setState(() => mesSelecionado = mes),
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: selecionado
                          ? ConfiguracoesMensaisPage.verdePoty
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selecionado
                            ? ConfiguracoesMensaisPage.verdePoty
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        meses[index],
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: selecionado
                              ? Colors.white
                              : ConfiguracoesMensaisPage.corTextoPrincipal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey.shade700,
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(
                      DateTime(anoSelecionado, mesSelecionado, 1),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ConfiguracoesMensaisPage.verdePoty,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text(
                      'Confirmar',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
