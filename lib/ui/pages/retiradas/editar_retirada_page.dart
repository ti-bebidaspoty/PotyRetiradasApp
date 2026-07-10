import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/historico_retirada_model.dart';
import 'package:potyretiradasapp/data/models/produto_configurado_mes_model.dart';
import 'package:potyretiradasapp/ui/pages/retiradas/editar_retirada_controller.dart';

class EditarRetiradaPage extends StatelessWidget {
  const EditarRetiradaPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EditarRetiradaController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: corFundo,
          appBar: AppBar(
            title: kIsWeb
                ? null
                : const Text(
                    'Editar Retirada',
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
                      padding: const EdgeInsets.only(right: 12),
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          onPressed: controller.carregarProdutosConfigurados,
                          icon: const Icon(Icons.refresh_rounded),
                          color: verdePoty,
                          tooltip: 'Atualizar',
                        ),
                      ),
                    ),
                  ],
          ),
          body: Obx(() {
            if (!controller.retiradaDisponivel.value) {
              return _SemDadosState();
            }

            if (controller.carregando.value) {
              return const Center(
                child: CircularProgressIndicator(
                  color: verdePoty,
                  strokeWidth: 3,
                ),
              );
            }

            return _EditarRetiradaContent(
              controller: controller,
              isDesktop: isDesktop,
            );
          }),
        );
      },
    );
  }
}

class _SemDadosState extends StatelessWidget {
  const _SemDadosState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 20),
            const Text(
              'Dados da retirada não disponíveis.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: EditarRetiradaPage.corTextoPrincipal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Acesse esta tela a partir do Histórico de Retiradas.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text(
                'Voltar',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: EditarRetiradaPage.verdePoty,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditarRetiradaContent extends StatelessWidget {
  final EditarRetiradaController controller;
  final bool isDesktop;

  const _EditarRetiradaContent({
    required this.controller,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: EditarRetiradaPage.verdePoty,
      onRefresh: controller.carregarProdutosConfigurados,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 36 : 20,
          vertical: isDesktop ? 30 : 12,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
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
                        width: 400,
                        child: Column(
                          children: [
                            _InfoRetiradaCard(controller: controller),
                            const SizedBox(height: 20),
                            _ProdutosAtuaisCard(controller: controller),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: _AdicionarProdutoCard(
                          controller: controller,
                          isDesktop: isDesktop,
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _InfoRetiradaCard(controller: controller),
                      const SizedBox(height: 20),
                      _ProdutosAtuaisCard(controller: controller),
                      const SizedBox(height: 20),
                      _AdicionarProdutoCard(
                        controller: controller,
                        isDesktop: isDesktop,
                      ),
                    ],
                  ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Desktop Top Bar ────────────────────────────────────────────────────────

class _DesktopTopBar extends StatelessWidget {
  final EditarRetiradaController controller;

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
                'Editar Retirada',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: EditarRetiradaPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Remova ou adicione produtos nesta retirada.',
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
            onTap: controller.carregarProdutosConfigurados,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.refresh_rounded,
                    color: EditarRetiradaPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: EditarRetiradaPage.verdePoty,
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

// ─── Info Retirada Card ──────────────────────────────────────────────────────

class _InfoRetiradaCard extends StatelessWidget {
  final EditarRetiradaController controller;

  const _InfoRetiradaCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final retirada = controller.retirada;

    final anoMes = retirada.anoMes.length == 6
        ? '${retirada.anoMes.substring(4, 6)}/${retirada.anoMes.substring(0, 4)}'
        : retirada.anoMes;

    final dataHora = retirada.dataHora;
    String dataTexto = '-';
    if (dataHora != null) {
      final dia = dataHora.day.toString().padLeft(2, '0');
      final mes = dataHora.month.toString().padLeft(2, '0');
      final hora = dataHora.hour.toString().padLeft(2, '0');
      final min = dataHora.minute.toString().padLeft(2, '0');
      dataTexto = '$dia/$mes/${dataHora.year} $hora:$min';
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.receipt_long_rounded,
            title: 'Informações da Retirada',
            subtitle: 'Dados gerais desta retirada.',
          ),
          const SizedBox(height: 20),
          _InfoRow(
            icon: Icons.badge_rounded,
            label: 'Colaborador',
            value: retirada.colaboradorNome ?? '-',
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.business_rounded,
            label: 'Unidade',
            value: retirada.unidadeDescricao ??
                retirada.unidadeId.toString(),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.calendar_month_rounded,
            label: 'Período',
            value: anoMes,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.person_rounded,
            label: 'Operador',
            value: retirada.operador,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.access_time_rounded,
            label: 'Data/Hora',
            value: dataTexto,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: EditarRetiradaPage.verdePoty.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon,
              size: 18, color: EditarRetiradaPage.verdePoty),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey.shade500,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: EditarRetiradaPage.corTextoPrincipal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Produtos Atuais Card ────────────────────────────────────────────────────

class _ProdutosAtuaisCard extends StatelessWidget {
  final EditarRetiradaController controller;

  const _ProdutosAtuaisCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.inventory_2_rounded,
            title: 'Produtos Atuais',
            subtitle: 'Remova produtos desta retirada.',
          ),
          const SizedBox(height: 20),
          Obx(() {
            if (controller.produtosRetirada.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 44,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nenhum produto nesta retirada.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.produtosRetirada.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final produto = controller.produtosRetirada[index];
                return _ProdutoRetiradaItem(
                  produto: produto,
                  controller: controller,
                );
              },
            );
          }),
        ],
      ),
    );
  }
}

class _ProdutoRetiradaItem extends StatelessWidget {
  final ProdutoHistoricoRetiradaModel produto;
  final EditarRetiradaController controller;

  const _ProdutoRetiradaItem({
    required this.produto,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: EditarRetiradaPage.verdePoty.withOpacity(0.1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.local_drink_rounded,
              color: EditarRetiradaPage.verdePoty,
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
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: EditarRetiradaPage.corTextoPrincipal,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${produto.quantidade} pct',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Obx(() {
            final desabilitado = controller.processando.value;

            return IconButton(
              onPressed:
                  desabilitado ? null : () => controller.excluirProduto(produto),
              icon: Icon(
                Icons.delete_outline_rounded,
                color: desabilitado
                    ? Colors.grey.shade300
                    : Colors.red.shade400,
                size: 22,
              ),
              tooltip: 'Remover produto',
              style: IconButton.styleFrom(
                backgroundColor: desabilitado
                    ? Colors.grey.shade100
                    : Colors.red.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Adicionar Produto Card ──────────────────────────────────────────────────

class _AdicionarProdutoCard extends StatelessWidget {
  final EditarRetiradaController controller;
  final bool isDesktop;

  const _AdicionarProdutoCard({
    required this.controller,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.add_shopping_cart_rounded,
            title: 'Adicionar Produto',
            subtitle: 'Selecione um produto configurado para este mês.',
          ),
          const SizedBox(height: 18),

          // Campo de pesquisa
          Obx(
            () => TextField(
              controller: controller.pesquisaProdutoController,
              onChanged: controller.pesquisarProdutos,
              textInputAction: TextInputAction.search,
              keyboardType: TextInputType.text,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: 'Pesquisar produto pelo nome...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: EditarRetiradaPage.verdePoty,
                ),
                suffixIcon: controller.termoPesquisaProduto.value.isEmpty
                    ? null
                    : IconButton(
                        onPressed: controller.limparPesquisa,
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: EditarRetiradaPage.verdePoty.withOpacity(0.14),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(
                    color: EditarRetiradaPage.verdePoty,
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Obx(() {
            final lista = controller.produtosConfiguradosFiltrados;

            if (controller.produtosConfigurados.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.shopping_basket_outlined,
                      size: 44,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nenhum produto configurado para este mês.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (lista.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(
                    'Nenhum produto encontrado.',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }

            final usarGrid = isDesktop && MediaQuery.of(context).size.width >= 1300;

            if (usarGrid) {
              return LayoutBuilder(
                builder: (context, gridConstraints) {
                  final larguraItem =
                      (gridConstraints.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final produto in lista)
                        SizedBox(
                          width: larguraItem,
                          child: _ProdutoConfiguradoItem(
                            produto: produto,
                            controller: controller,
                          ),
                        ),
                    ],
                  );
                },
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: lista.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                return _ProdutoConfiguradoItem(
                  produto: lista[index],
                  controller: controller,
                );
              },
            );
          }),
        ],
      ),
    );
  }
}

class _ProdutoConfiguradoItem extends StatelessWidget {
  final ProdutoConfiguradoMesModel produto;
  final EditarRetiradaController controller;

  const _ProdutoConfiguradoItem({
    required this.produto,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final desabilitado = controller.processando.value;

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: EditarRetiradaPage.verdePoty.withOpacity(0.12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Imagem do produto
                _ImagemProduto(produto: produto),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        produto.produtoDescricao,
                        softWrap: true,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          height: 1.25,
                          color: EditarRetiradaPage.corTextoPrincipal,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 14,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Limite: ${produto.minimo}–${produto.maximo}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                IconButton(
                  onPressed: desabilitado
                      ? null
                      : () => _abrirBottomSheetQuantidade(context, produto),
                  icon: Icon(
                    Icons.add_circle_rounded,
                    color: desabilitado
                        ? Colors.grey.shade300
                        : EditarRetiradaPage.verdePoty,
                    size: 28,
                  ),
                  tooltip: 'Adicionar produto',
                  style: IconButton.styleFrom(
                    backgroundColor: desabilitado
                        ? Colors.grey.shade100
                        : EditarRetiradaPage.verdePoty.withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Future<void> _abrirBottomSheetQuantidade(
    BuildContext context,
    ProdutoConfiguradoMesModel produto,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QuantidadeBottomSheet(
        produto: produto,
        controller: controller,
      ),
    );
  }
}

// ─── Bottom Sheet de Quantidade ──────────────────────────────────────────────

class _QuantidadeBottomSheet extends StatefulWidget {
  final ProdutoConfiguradoMesModel produto;
  final EditarRetiradaController controller;

  const _QuantidadeBottomSheet({
    required this.produto,
    required this.controller,
  });

  @override
  State<_QuantidadeBottomSheet> createState() =>
      _QuantidadeBottomSheetState();
}

class _QuantidadeBottomSheetState extends State<_QuantidadeBottomSheet> {
  late int quantidade;

  // Limite máximo real = menor entre produto.maximo e o limite restante do tipo
  int get _limiteMaximo {
    final limiteRestante = widget.controller.limiteRestante;
    final limiteRestanteValido = limiteRestante > 0;
    if (!limiteRestanteValido) return widget.produto.maximo;
    return limiteRestante < widget.produto.maximo
        ? limiteRestante
        : widget.produto.maximo;
  }

  @override
  void initState() {
    super.initState();
    final minimo = widget.produto.minimo > 0 ? widget.produto.minimo : 1;
    quantidade = minimo.clamp(1, _limiteMaximo.clamp(1, widget.produto.maximo));
  }

  void _incrementar() {
    if (quantidade < _limiteMaximo) {
      setState(() => quantidade++);
    }
  }

  void _decrementar() {
    final minimo = widget.produto.minimo > 0 ? widget.produto.minimo : 1;
    if (quantidade > minimo) {
      setState(() => quantidade--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final limiteRestante = widget.controller.limiteRestante;
    final tipo = widget.controller.tipoColaborador.value;
    final limiteMaximo = _limiteMaximo;
    final atingiuLimite = limiteRestante == 0 && tipo != null && tipo.quantidadeRetirada > 0;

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
            // Handle
            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 20),

            // Cabeçalho com imagem
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _ImagemProduto(
                  produto: widget.produto,
                  tamanho: 52,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Adicionar Produto',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: EditarRetiradaPage.corTextoPrincipal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.produto.produtoDescricao,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Aviso quando limite do tipo está esgotado
            if (atingiuLimite) ...[              
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.orange.shade100),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: Colors.orange.shade700, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Limite atingido para o tipo ${tipo!.descricao}. Máximo: ${tipo.quantidadeRetirada} item(ns).',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Seletor de quantidade
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: atingiuLimite ? null : _decrementar,
                    icon: const Icon(Icons.remove_rounded),
                    color: EditarRetiradaPage.verdePoty,
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            atingiuLimite ? '0' : quantidade.toString(),
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: EditarRetiradaPage.corTextoPrincipal,
                            ),
                          ),
                          Text(
                            'pacote(s)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: atingiuLimite ? null : _incrementar,
                    icon: const Icon(Icons.add_rounded),
                    color: EditarRetiradaPage.verdePoty,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Legenda de limites
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LimiteBadge(
                  label: 'Mín',
                  valor: widget.produto.minimo,
                  cor: Colors.blue,
                ),
                const SizedBox(width: 8),
                _LimiteBadge(
                  label: 'Máx produto',
                  valor: widget.produto.maximo,
                  cor: EditarRetiradaPage.verdePoty,
                ),
                if (tipo != null && tipo.quantidadeRetirada > 0) ...[  
                  const SizedBox(width: 8),
                  _LimiteBadge(
                    label: 'Restante',
                    valor: limiteRestante,
                    cor: limiteRestante > 0
                        ? Colors.orange.shade700
                        : Colors.red.shade400,
                  ),
                ],
              ],
            ),

            const SizedBox(height: 22),

            // Botões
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
                    onPressed: atingiuLimite
                        ? null
                        : () async {
                            Navigator.of(context).pop();
                            await widget.controller.adicionarProduto(
                              widget.produto,
                              quantidade,
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EditarRetiradaPage.verdePoty,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text(
                      'Adicionar',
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

class _LimiteBadge extends StatelessWidget {
  final String label;
  final int valor;
  final Color cor;

  const _LimiteBadge({
    required this.label,
    required this.valor,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: cor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $valor',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: cor,
        ),
      ),
    );
  }
}

// ─── Shared Widgets ──────────────────────────────────────────────────────────

class _ImagemProduto extends StatelessWidget {
  final ProdutoConfiguradoMesModel produto;
  final double tamanho;

  const _ImagemProduto({required this.produto, this.tamanho = 58});

  @override
  Widget build(BuildContext context) {
    final imagem = produto.imagem;
    final temImagem = imagem != null && imagem.isNotEmpty;

    return GestureDetector(
      onTap: temImagem ? () => _abrirImagem(context, imagem) : null,
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: EditarRetiradaPage.verdePoty.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: [
            if (temImagem)
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              Positioned.fill(
                child: temImagem
                    ? Image.network(
                        imagem,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const _ProdutoPlaceholder(),
                      )
                    : const _ProdutoPlaceholder(),
              ),
              if (temImagem)
                Positioned(
                  right: 3,
                  bottom: 3,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.open_in_full_rounded,
                      color: Colors.white,
                      size: 9,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _abrirImagem(BuildContext context, String imagemUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.92),
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4,
                    child: Center(
                      child: Image.network(
                        imagemUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) {
                          return const Text(
                            'Não foi possível carregar a imagem.',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.14),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProdutoPlaceholder extends StatelessWidget {
  const _ProdutoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: EditarRetiradaPage.verdePoty.withOpacity(0.05),
      child: const Icon(
        Icons.local_drink_rounded,
        color: EditarRetiradaPage.verdePoty,
        size: 28,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: EditarRetiradaPage.verdePoty.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: EditarRetiradaPage.verdePoty, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: EditarRetiradaPage.corTextoPrincipal,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
