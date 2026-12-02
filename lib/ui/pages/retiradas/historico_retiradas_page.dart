import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:potyretiradasapp/core/utils/numero_formatter.dart';
import 'package:potyretiradasapp/data/models/historico_retirada_model.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';
import 'package:potyretiradasapp/ui/pages/retiradas/historico_retiradas_controller.dart';
import 'package:potyretiradasapp/ui/widgets/ano_mes_picker_card.dart';

class HistoricoRetiradasPage extends StatelessWidget {
  const HistoricoRetiradasPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HistoricoRetiradasController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: corFundo,
          appBar: AppBar(
            title: kIsWeb
                ? null
                : const Text(
              'Histórico de Retiradas',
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
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    onPressed: () =>
                        Get.toNamed(AppRoutes.colaboradoresSemRetirada),
                    icon: const Icon(Icons.person_off_outlined),
                    color: verdePoty,
                    tooltip: 'Colaboradores sem retirada',
                  ),
                ),
              ),
              Obx(() {
                final gerando = controller.gerandoPdf.value;
                final possuiDados = !controller.carregando.value &&
                    controller.resumoProdutosRelatorio.isNotEmpty;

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
                    onPressed: controller.buscar,
                    icon: const Icon(Icons.refresh_rounded),
                    color: verdePoty,
                    tooltip: 'Atualizar',
                  ),
                ),
              ),
            ],
          ),
          body: Obx(
                () {
              if (controller.carregando.value) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: verdePoty,
                    strokeWidth: 3,
                  ),
                );
              }

              return _HistoricoContent(
                controller: controller,
                isDesktop: isDesktop,
              );
            },
          ),
        );
      },
    );
  }
}

class _HistoricoContent extends StatelessWidget {
  final HistoricoRetiradasController controller;
  final bool isDesktop;

  const _HistoricoContent({
    required this.controller,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: HistoricoRetiradasPage.verdePoty,
      onRefresh: controller.buscar,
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
              final retiradas = controller.retiradasPaginadas;
              final resumo = controller.resumoProdutos;

              if (isDesktop) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HistoricoDesktopTopBar(controller: controller),
                    const SizedBox(height: 28),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 360,
                          child: Column(
                            children: [
                              _FiltroPeriodoCard(controller: controller),
                              const SizedBox(height: 20),
                              _ResumoGeralCard(controller: controller),
                              const SizedBox(height: 20),
                              _ResumoProdutosCard(
                                resumo: resumo,
                                controller: controller,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            children: [
                              if (controller.periodoSelecionado.value != null) ...[
                                _ResumoDiarioCard(controller: controller),
                                const SizedBox(height: 16),
                              ],
                              _PesquisaCard(controller: controller),
                              const SizedBox(height: 16),
                              _RetiradasPainel(
                                retiradas: retiradas,
                                controller: controller,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                );
              }

              return Column(
                children: [
                  _FiltroPeriodoCard(controller: controller),
                  const SizedBox(height: 24),
                  _ResumoGeralCard(controller: controller),
                  const SizedBox(height: 24),
                  _ResumoProdutosCard(
                    resumo: resumo,
                    controller: controller,
                  ),
                  const SizedBox(height: 24),
                  if (controller.periodoSelecionado.value != null) ...[
                    _ResumoDiarioCard(controller: controller),
                    const SizedBox(height: 16),
                  ],
                  _PesquisaCard(controller: controller),
                  const SizedBox(height: 16),
                  _RetiradasPainel(
                    retiradas: retiradas,
                    controller: controller,
                    mostrarContainer: false,
                  ),
                  const SizedBox(height: 40),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _FiltroPeriodoCard extends StatelessWidget {
  final HistoricoRetiradasController controller;
  const _FiltroPeriodoCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final periodo = controller.periodoSelecionado.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (periodo == null)
          AnoMesPickerCard(
            anoMesController: controller.anoMesController,
            onBuscar: controller.buscarMensal,
          )
        else
          TextButton.icon(
            onPressed: controller.buscarMensal,
            icon: const Icon(Icons.calendar_month_rounded),
            label: const Text('Voltar à consulta mensal'),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            if (controller.gerandoPdf.value || controller.carregando.value) return;
            final hoje = DateUtils.dateOnly(DateTime.now());
            final selecionado = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100, 12, 31),
              initialDateRange: periodo ?? DateTimeRange(
                start: DateTime(hoje.year, hoje.month, 1),
                end: hoje,
              ),
              helpText: 'Selecione o período das retiradas',
              saveText: 'Consultar',
            );
            if (selecionado != null) {
              await controller.selecionarPeriodo(selecionado);
            }
          },
          icon: const Icon(Icons.date_range_rounded),
          label: Text(periodo == null
              ? 'Consultar por período'
              : controller.referenciaRelatorio),
        ),
      ],
    );
  }
}

class _ResumoDiarioCard extends StatelessWidget {
  final HistoricoRetiradasController controller;
  const _ResumoDiarioCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final dias = controller.resumoDiario;
      return Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Retiradas por dia',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              if (dias.isEmpty) const Text('Sem retiradas no período.'),
              for (final dia in dias.entries)
                ExpansionTile(
                  key: ValueKey(dia.key),
                  title: Text(controller.formatarDia(dia.key)),
                  subtitle: Text(
                    '${NumeroFormatter.quantidade(dia.value.fold<int>(0, (t, p) => t + p.quantidadeTotal))} pacotes • '
                        '${NumeroFormatter.quantidade(dia.value.fold<int>(0, (t, p) => t + p.quantidadeTotal * controller.unidadesPorPacote(p.produtoDescricao)))} unidades',
                  ),
                  children: [
                    for (final produto in dia.value)
                      _ProdutoResumoItem(produto: produto, controller: controller),
                  ],
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _HistoricoDesktopTopBar extends StatelessWidget {
  final HistoricoRetiradasController controller;

  const _HistoricoDesktopTopBar({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Histórico de Retiradas',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: HistoricoRetiradasPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Consulte retiradas por período, colaborador, operador, unidade ou produto.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: () => Get.toNamed(AppRoutes.colaboradoresSemRetirada),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.person_off_outlined,
                    color: HistoricoRetiradasPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Não retiraram',
                    style: TextStyle(
                      color: HistoricoRetiradasPage.verdePoty,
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
          final possuiDados = !controller.carregando.value &&
              controller.resumoProdutosRelatorio.isNotEmpty;

          return Tooltip(
            message: possuiDados
                ? 'Gerar relatório PDF do período selecionado'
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
                          : HistoricoRetiradasPage.verdePoty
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
                          color: HistoricoRetiradasPage.verdePoty,
                        ),
                      )
                          : Icon(
                        Icons.picture_as_pdf_rounded,
                        color: possuiDados
                            ? HistoricoRetiradasPage.verdePoty
                            : Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        gerando ? 'Salvando...' : 'Gerar PDF',
                        style: TextStyle(
                          color: gerando || !possuiDados
                              ? Colors.grey
                              : HistoricoRetiradasPage.verdePoty,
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
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: controller.buscar,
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
                    color: HistoricoRetiradasPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: HistoricoRetiradasPage.verdePoty,
                      fontWeight: FontWeight.w800,
                    ),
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

class _RetiradasPainel extends StatelessWidget {
  final List<HistoricoRetiradaModel> retiradas;
  final HistoricoRetiradasController controller;
  final bool mostrarContainer;

  const _RetiradasPainel({
    required this.retiradas,
    required this.controller,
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
                  color: HistoricoRetiradasPage.verdePoty.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: HistoricoRetiradasPage.verdePoty,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${controller.totalRetiradasFiltradas} retirada(s) encontrada(s)',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: HistoricoRetiradasPage.corTextoPrincipal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],

        if (retiradas.isEmpty)
          const _HistoricoVazio()
        else ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: retiradas.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              return _RetiradaCard(
                retirada: retiradas[index],
                controller: controller,
              );
            },
          ),

          if (controller.totalPaginas > 1) ...[
            const SizedBox(height: 22),
            _PaginacaoHistorico(controller: controller),
          ],
        ],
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

class _PaginacaoHistorico extends StatelessWidget {
  final HistoricoRetiradasController controller;

  const _PaginacaoHistorico({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final paginaAtual = controller.paginaAtual.value;
      final totalPaginas = controller.totalPaginas;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Text(
              'Exibindo ${controller.indiceInicialPagina} a '
                  '${controller.indiceFinalPagina} de '
                  '${controller.totalRetiradasFiltradas}',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Página anterior',
                  onPressed: controller.possuiPaginaAnterior
                      ? controller.paginaAnterior
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: HistoricoRetiradasPage.verdePoty,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$paginaAtual / $totalPaginas',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Próxima página',
                  onPressed: controller.possuiProximaPagina
                      ? controller.proximaPagina
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}


class _HistoricoVazio extends StatelessWidget {
  const _HistoricoVazio();

  @override
  Widget build(BuildContext context) {
    return Container(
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
            Icons.history_toggle_off_rounded,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'Nenhuma retirada encontrada.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _FiltroAnoMesCard extends StatefulWidget {
  final HistoricoRetiradasController controller;

  const _FiltroAnoMesCard({required this.controller});

  @override
  State<_FiltroAnoMesCard> createState() => _FiltroAnoMesCardState();
}

class _FiltroAnoMesCardState extends State<_FiltroAnoMesCard> {
  @override
  Widget build(BuildContext context) {
    final anoMesTexto = _formatarAnoMesTela(
      widget.controller.anoMesController.text,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _ActionField(
                  label: 'Ano / Mês',
                  value: anoMesTexto,
                  placeholder: 'Selecionar mês',
                  icon: Icons.calendar_month_rounded,
                  suffixIcon: Icons.event_rounded,
                  enabled: true,
                  onTap: () => _abrirSeletorAnoMes(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _abrirSeletorAnoMes(BuildContext context) async {
    final inicial = _obterAnoMesInicial(
      widget.controller.anoMesController.text,
    );

    final selecionado = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _AnoMesPickerBottomSheet(
          dataInicial: inicial,
        );
      },
    );

    if (selecionado == null) {
      return;
    }

    final mes = selecionado.month.toString().padLeft(2, '0');

    setState(() {
      widget.controller.anoMesController.text = '${selecionado.year}$mes';
    });

    await widget.controller.buscar();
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

    if (texto.length != 6) {
      return texto;
    }

    final ano = texto.substring(0, 4);
    final mes = texto.substring(4, 6);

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

    final mesNome = meses[mes];

    if (mesNome == null) {
      return texto;
    }

    return '$mesNome / $ano';
  }
}

class _ActionField extends StatelessWidget {
  final String label;
  final String value;
  final String placeholder;
  final IconData icon;
  final IconData suffixIcon;
  final bool enabled;
  final VoidCallback? onTap;
  final String? helperText;

  const _ActionField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.icon,
    required this.suffixIcon,
    required this.enabled,
    required this.onTap,
    this.helperText,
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
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: enabled ? const Color(0xFFF9FAFB) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: enabled
                      ? HistoricoRetiradasPage.verdePoty.withOpacity(0.14)
                      : Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: enabled
                          ? HistoricoRetiradasPage.verdePoty.withOpacity(0.10)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      size: 21,
                      color: enabled
                          ? HistoricoRetiradasPage.verdePoty
                          : Colors.grey.shade500,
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
                            ? HistoricoRetiradasPage.corTextoPrincipal
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Icon(
                    suffixIcon,
                    size: 22,
                    color: enabled
                        ? HistoricoRetiradasPage.verdePoty
                        : Colors.grey.shade500,
                  ),
                ],
              ),
            ),
          ),
        ),

        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ],
    );
  }
}

class _AnoMesPickerBottomSheet extends StatefulWidget {
  final DateTime dataInicial;

  const _AnoMesPickerBottomSheet({
    required this.dataInicial,
  });

  @override
  State<_AnoMesPickerBottomSheet> createState() =>
      _AnoMesPickerBottomSheetState();
}

class _AnoMesPickerBottomSheetState extends State<_AnoMesPickerBottomSheet> {
  late int anoSelecionado;
  late int mesSelecionado;

  final meses = const [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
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
                    color: HistoricoRetiradasPage.verdePoty.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.calendar_month_rounded,
                    color: HistoricoRetiradasPage.verdePoty,
                  ),
                ),

                const SizedBox(width: 12),

                const Expanded(
                  child: Text(
                    'Selecionar Ano / Mês',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: HistoricoRetiradasPage.corTextoPrincipal,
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
                    onPressed: () {
                      setState(() {
                        anoSelecionado--;
                      });
                    },
                    icon: const Icon(Icons.chevron_left_rounded),
                    color: HistoricoRetiradasPage.verdePoty,
                  ),

                  Expanded(
                    child: Center(
                      child: Text(
                        anoSelecionado.toString(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: HistoricoRetiradasPage.corTextoPrincipal,
                        ),
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        anoSelecionado++;
                      });
                    },
                    icon: const Icon(Icons.chevron_right_rounded),
                    color: HistoricoRetiradasPage.verdePoty,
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
                  onTap: () {
                    setState(() {
                      mesSelecionado = mes;
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: selecionado
                          ? HistoricoRetiradasPage.verdePoty
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selecionado
                            ? HistoricoRetiradasPage.verdePoty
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
                              : HistoricoRetiradasPage.corTextoPrincipal,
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
                    onPressed: () {
                      Navigator.of(context).pop(
                        DateTime(anoSelecionado, mesSelecionado, 1),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HistoricoRetiradasPage.verdePoty,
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

class _ResumoGeralCard extends StatelessWidget {
  final HistoricoRetiradasController controller;

  const _ResumoGeralCard({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Lê as variáveis reativas diretamente
      // dentro do escopo do Obx.
      final quantidadeRetiradas =
          controller.retiradasFiltradas.length;

      final quantidadePacotes =
          controller.quantidadeTotalMes;

      final quantidadeUnidades =
          controller.quantidadeTotalUnidadesMes;

      final anoMesFormatado =
          controller.referenciaRelatorio;

      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              HistoricoRetiradasPage.verdePoty,
              HistoricoRetiradasPage.verdeEscuro,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: HistoricoRetiradasPage.verdePoty
                  .withOpacity(0.24),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius:
                    BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.auto_graph_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resumo de $anoMesFormatado',
                        style: TextStyle(
                          color: Colors.white
                              .withOpacity(0.9),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 2),

                      const Text(
                        'Total do Período',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            LayoutBuilder(
              builder: (context, constraints) {
                final usarLinhaUnica =
                    constraints.maxWidth >= 520;

                final retiradasBox = _ResumoMiniBox(
                  titulo: 'Retiradas',
                  valor:
                  NumeroFormatter.quantidade(quantidadeRetiradas),
                  icon: Icons.receipt_long_rounded,
                );

                final pacotesBox = _ResumoMiniBox(
                  titulo: 'Pacotes',
                  valor:
                  NumeroFormatter.quantidade(quantidadePacotes),
                  icon: Icons.inventory_2_rounded,
                );

                final unidadesBox = _ResumoMiniBox(
                  titulo: 'Unidades',
                  valor:
                  NumeroFormatter.quantidade(quantidadeUnidades),
                  icon: Icons.local_drink_rounded,
                );

                if (usarLinhaUnica) {
                  return Row(
                    children: [
                      Expanded(
                        child: retiradasBox,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: pacotesBox,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: unidadesBox,
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: retiradasBox,
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: pacotesBox,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      child: unidadesBox,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    });
  }
}


class _ResumoMiniBox extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icon;

  const _ResumoMiniBox({
    required this.titulo,
    required this.valor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(height: 10),
          Text(
            valor,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 24,
            ),
          ),
          Text(
            titulo,
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResumoProdutosCard extends StatelessWidget {
  final List<ProdutoResumoHistoricoModel> resumo;
  final HistoricoRetiradasController controller;

  const _ResumoProdutosCard({
    required this.resumo,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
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
                Icons.analytics_outlined,
                color: HistoricoRetiradasPage.verdePoty,
                size: 22,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Itens mais Retirados',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: HistoricoRetiradasPage.corTextoPrincipal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (resumo.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Sem dados para exibir.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: resumo.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final produto = resumo[index];
                return _ProdutoResumoItem(
                  produto: produto,
                  controller: controller,
                );
              },
            ),
            if (resumo.length > resumo.length) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '+${resumo.length - resumo.length} produto(s) no total',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ProdutoResumoItem extends StatelessWidget {
  final ProdutoResumoHistoricoModel produto;
  final HistoricoRetiradasController controller;

  const _ProdutoResumoItem({
    required this.produto,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final quantidadePacotes = produto.quantidadeTotal;

    final quantidadePorPacote = controller.unidadesPorPacote(
      produto.produtoDescricao,
    );

    final quantidadeUnidades = controller.calcularQuantidadeUnidades(
      produtoDescricao: produto.produtoDescricao,
      quantidadePacotes: quantidadePacotes,
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_drink_rounded,
              color: HistoricoRetiradasPage.verdePoty,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produto.produtoDescricao ?? produto.produtoId,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ID: ${produto.produtoId}',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '1 pacote = $quantidadePorPacote unidades',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: HistoricoRetiradasPage.verdePoty.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '${NumeroFormatter.quantidade(quantidadePacotes)} pct',
                  style: const TextStyle(
                    color: HistoricoRetiradasPage.verdePoty,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '${NumeroFormatter.quantidade(quantidadeUnidades)} un',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class _PesquisaCard extends StatelessWidget {
  final HistoricoRetiradasController controller;

  const _PesquisaCard({required this.controller});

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
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: HistoricoRetiradasPage.corTextoPrincipal,
        ),
        decoration: InputDecoration(
          hintText: 'Pesquisar colaborador, produto, operador ou unidade...',
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: HistoricoRetiradasPage.verdePoty,
          ),
          suffixIcon: Obx(
                () => controller.termoPesquisa.value.isNotEmpty
                ? IconButton(
              onPressed: controller.limparPesquisa,
              icon: const Icon(
                Icons.close_rounded,
                size: 20,
              ),
            )
                : const SizedBox.shrink(),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(22),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _RetiradaCard extends StatelessWidget {
  final HistoricoRetiradaModel retirada;
  final HistoricoRetiradasController controller;

  const _RetiradaCard({
    required this.retirada,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final totalUnidades = controller.quantidadeTotalUnidadesRetirada(retirada);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 8,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: HistoricoRetiradasPage.verdePoty.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: HistoricoRetiradasPage.verdePoty,
              size: 24,
            ),
          ),
          title: Text(
            retirada.colaboradorNome ?? 'Colaborador',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: HistoricoRetiradasPage.corTextoPrincipal,
            ),
          ),
          subtitle: Text(
            '${controller.formatarData(retirada.dataHora)} '
                '• ${NumeroFormatter.quantidade(retirada.quantidadeTotal)} pct '
                '• ${NumeroFormatter.quantidade(totalUnidades)} un',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          children: [
            const Divider(height: 1, thickness: 0.5),
            const SizedBox(height: 16),
            _LinhaInfo(
              label: 'Retirado por',
              value: retirada.retiradoPor ?? '-',
            ),
            _LinhaInfo(
              label: 'Operador',
              value: retirada.operador,
            ),
            _LinhaInfo(
              label: 'Unidade',
              value: retirada.unidadeDescricao ?? retirada.unidadeId.toString(),
            ),
            const SizedBox(height: 20),
            const Text(
              'PRODUTOS',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 11,
                color: Colors.grey,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            ...retirada.produtos.map((produto) {
              final quantidadePacotes = produto.quantidade;

              final quantidadePorPacote = controller.unidadesPorPacote(
                produto.produtoDescricao,
              );

              final quantidadeUnidades = controller.calcularQuantidadeUnidades(
                produtoDescricao: produto.produtoDescricao,
                quantidadePacotes: quantidadePacotes,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: HistoricoRetiradasPage.verdePoty,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            produto.produtoDescricao ?? produto.produtoId,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '1 pacote = $quantidadePorPacote unidades',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${NumeroFormatter.quantidade(quantidadePacotes)} pct',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: HistoricoRetiradasPage.verdePoty,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${NumeroFormatter.quantidade(quantidadeUnidades)} un',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Colors.blue.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Get.toNamed(
                  AppRoutes.editarRetiradaComId(
                    retirada.retiradaMensalId,
                  ),
                  arguments: retirada,
                ),
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text(
                  'Editar Produtos',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: HistoricoRetiradasPage.verdePoty,
                  side: BorderSide(
                    color: HistoricoRetiradasPage.verdePoty.withOpacity(0.4),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _LinhaInfo extends StatelessWidget {
  final String label;
  final String value;
  const _LinhaInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w700, fontSize: 13),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: HistoricoRetiradasPage.corTextoPrincipal),
            ),
          ),
        ],
      ),
    );
  }
}
