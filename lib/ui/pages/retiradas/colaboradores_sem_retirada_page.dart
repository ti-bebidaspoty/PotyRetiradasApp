import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/core/utils/numero_formatter.dart';
import 'package:potyretiradasapp/data/models/colaborador_nao_retirou_model.dart';
import 'package:potyretiradasapp/ui/pages/retiradas/colaboradores_sem_retirada_controller.dart';
import 'package:potyretiradasapp/ui/widgets/ano_mes_picker_card.dart';

class ColaboradoresSemRetiradaPage extends StatelessWidget {
  const ColaboradoresSemRetiradaPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ColaboradoresSemRetiradaController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: corFundo,
          appBar: AppBar(
            title: kIsWeb
                ? null
                : const Text(
                    'Colaboradores sem Retirada',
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
                          onPressed: controller.buscar,
                          icon: const Icon(Icons.refresh_rounded),
                          color: verdePoty,
                          tooltip: 'Atualizar',
                        ),
                      ),
                    ),
                  ],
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

            return _ColaboradoresContent(
              controller: controller,
              isDesktop: isDesktop,
            );
          }),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _ColaboradoresContent extends StatelessWidget {
  const _ColaboradoresContent({
    required this.controller,
    required this.isDesktop,
  });

  final ColaboradoresSemRetiradaController controller;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: ColaboradoresSemRetiradaPage.verdePoty,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDesktop) ...[
                  _DesktopTopBar(controller: controller),
                  const SizedBox(height: 28),
                ],
                AnoMesPickerCard(
                  anoMesController: controller.anoMesController,
                  onBuscar: controller.buscar,
                ),
                const SizedBox(height: 20),
                _ResumoCard(controller: controller),
                const SizedBox(height: 20),
                _PesquisaCard(controller: controller),
                const SizedBox(height: 16),
                _ListaColaboradores(controller: controller),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _DesktopTopBar extends StatelessWidget {
  const _DesktopTopBar({required this.controller});

  final ColaboradoresSemRetiradaController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Colaboradores sem Retirada',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: ColaboradoresSemRetiradaPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Consulte os colaboradores que ainda não realizaram a retirada no período selecionado.',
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
            onTap: controller.buscar,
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
                    Icons.refresh_rounded,
                    color: ColaboradoresSemRetiradaPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: ColaboradoresSemRetiradaPage.verdePoty,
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

// ─────────────────────────────────────────────────────────────────────────────

class _ResumoCard extends StatelessWidget {
  const _ResumoCard({required this.controller});

  final ColaboradoresSemRetiradaController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.colaboradores.length;
      final periodoExtenso = controller.anoMesPorExtenso;

      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              ColaboradoresSemRetiradaPage.verdePoty,
              ColaboradoresSemRetiradaPage.verdeEscuro,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: ColaboradoresSemRetiradaPage.verdePoty.withOpacity(0.24),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.20),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.person_off_outlined,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Referência',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    periodoExtenso,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  NumeroFormatter.quantidade(total),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 28,
                  ),
                ),
                Text(
                  total == 1 ? 'pendente' : 'pendentes',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _PesquisaCard extends StatelessWidget {
  const _PesquisaCard({required this.controller});

  final ColaboradoresSemRetiradaController controller;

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
          color: ColaboradoresSemRetiradaPage.corTextoPrincipal,
        ),
        decoration: InputDecoration(
          hintText: 'Pesquisar colaborador...',
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: ColaboradoresSemRetiradaPage.verdePoty,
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

// ─────────────────────────────────────────────────────────────────────────────

class _ListaColaboradores extends StatelessWidget {
  const _ListaColaboradores({required this.controller});

  final ColaboradoresSemRetiradaController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final todos = controller.colaboradores.toList();
      final filtrados = controller.colaboradoresFiltrados;
      final temPesquisa = controller.termoPesquisa.value.trim().isNotEmpty;

      // API retornou lista vazia — estado positivo
      if (todos.isEmpty) {
        return _TodosRetiraramVazio(
          periodoExtenso: controller.anoMesPorExtenso,
        );
      }

      // Pesquisa sem resultado
      if (filtrados.isEmpty) {
        return const _PesquisaSemResultado();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _textoContagem(
              filtrados: filtrados.length,
              total: todos.length,
              temPesquisa: temPesquisa,
            ),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 14),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtrados.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) =>
                _ColaboradorCard(colaborador: filtrados[index]),
          ),
        ],
      );
    });
  }

  String _textoContagem({
    required int filtrados,
    required int total,
    required bool temPesquisa,
  }) {
    final tStr = NumeroFormatter.quantidade(total);

    if (temPesquisa) {
      final fStr = NumeroFormatter.quantidade(filtrados);
      final sufixo =
          total == 1 ? 'colaborador encontrado' : 'colaboradores encontrados';
      return '$fStr de $tStr $sufixo';
    }

    final sufixo =
        total == 1 ? 'colaborador pendente' : 'colaboradores pendentes';
    return '$tStr $sufixo';
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _ColaboradorCard extends StatelessWidget {
  const _ColaboradorCard({required this.colaborador});

  final ColaboradorNaoRetirouModel colaborador;

  @override
  Widget build(BuildContext context) {
    final iniciais = _obterIniciais(colaborador.colaboradorNome);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor:
                  ColaboradoresSemRetiradaPage.verdePoty.withOpacity(0.12),
              child: iniciais != null
                  ? Text(
                      iniciais,
                      style: const TextStyle(
                        color: ColaboradoresSemRetiradaPage.verdePoty,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    )
                  : const Icon(
                      Icons.person_outline_rounded,
                      color: ColaboradoresSemRetiradaPage.verdePoty,
                      size: 20,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    colaborador.colaboradorNome ??
                        'Colaborador ${colaborador.colaboradorId}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: ColaboradoresSemRetiradaPage.corTextoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'ID: ${colaborador.colaboradorId}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${colaborador.unidadeDescricao ?? '-'} • Unidade ${colaborador.unidadeId}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _obterIniciais(String? nome) {
    if (nome == null || nome.trim().isEmpty) return null;

    final partes = nome
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (partes.isEmpty) return null;
    if (partes.length == 1) return partes[0][0].toUpperCase();

    return '${partes[0][0]}${partes.last[0]}'.toUpperCase();
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _TodosRetiraramVazio extends StatelessWidget {
  const _TodosRetiraramVazio({required this.periodoExtenso});

  final String periodoExtenso;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFC8E6C9)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 64,
            color: ColaboradoresSemRetiradaPage.verdePoty,
          ),
          const SizedBox(height: 16),
          Text(
            'Todos os colaboradores realizaram\na retirada em $periodoExtenso.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ColaboradoresSemRetiradaPage.verdePoty,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _PesquisaSemResultado extends StatelessWidget {
  const _PesquisaSemResultado();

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
            Icons.search_off_rounded,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'Nenhum colaborador encontrado\npara a pesquisa informada.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
