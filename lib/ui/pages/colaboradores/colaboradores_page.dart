import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:potyretiradasapp/data/models/colaborador_model.dart';
import 'package:potyretiradasapp/ui/pages/colaboradores/colaboradores_controller.dart';

class ColaboradoresPage extends StatelessWidget {
  const ColaboradoresPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ColaboradoresController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: corFundo,
          appBar: AppBar(
            title: kIsWeb
                ? null
                : const Text(
              'Colaboradores',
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
                'Novo Colaborador',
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

class _ColaboradoresContent extends StatelessWidget {
  final ColaboradoresController controller;
  final bool isDesktop;

  const _ColaboradoresContent({
    required this.controller,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: ColaboradoresPage.verdePoty,
      onRefresh: () => controller.listar(),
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
              final colaboradores = controller.colaboradoresPaginados;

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
                          width: 360,
                          child: Column(
                            children: [
                              _ResumoColaboradoresCard(controller: controller),
                              const SizedBox(height: 20),
                              _PesquisaColaboradoresCard(controller: controller),
                              const SizedBox(height: 20),
                              _ItensPorPaginaCard(controller: controller),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _ColaboradoresPainel(
                            colaboradores: colaboradores,
                            controller: controller,
                            isDesktop: true,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _ResumoColaboradoresCard(controller: controller),
                    const SizedBox(height: 20),
                    _PesquisaColaboradoresCard(controller: controller),
                    const SizedBox(height: 14),
                    _ItensPorPaginaCard(controller: controller),
                    const SizedBox(height: 16),
                    _ColaboradoresPainel(
                      colaboradores: colaboradores,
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
  final ColaboradoresController controller;

  const _DesktopTopBar({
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
                'Colaboradores',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: ColaboradoresPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Consulte, cadastre e gerencie colaboradores da sua unidade.',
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
                    color: ColaboradoresPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: ColaboradoresPage.verdePoty,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Obx(
              () => controller.administradorLogado.value
              ? ElevatedButton.icon(
            onPressed: controller.novo,
            icon: const Icon(Icons.person_add_rounded),
            label: const Text('Novo Colaborador'),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColaboradoresPage.verdePoty,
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

class _ResumoColaboradoresCard extends StatelessWidget {
  final ColaboradoresController controller;

  const _ResumoColaboradoresCard({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.colaboradores.length;
      final ativos = controller.colaboradores.where((c) => c.status).length;
      final inativos = total - ativos;
      final filtrados = controller.colaboradoresFiltrados.length;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              ColaboradoresPage.verdePoty,
              ColaboradoresPage.verdeEscuro,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: ColaboradoresPage.verdePoty.withOpacity(0.22),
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
                  Icons.people_alt_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Resumo de Colaboradores',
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
                    titulo: 'Total',
                    valor: total.toString(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResumoBox(
                    titulo: 'Ativos',
                    valor: ativos.toString(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResumoBox(
                    titulo: 'Inativos',
                    valor: inativos.toString(),
                  ),
                ),
              ],
            ),
            if (controller.termoPesquisa.value.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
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
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
        ),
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

class _PesquisaColaboradoresCard extends StatelessWidget {
  final ColaboradoresController controller;

  const _PesquisaColaboradoresCard({
    required this.controller,
  });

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
          color: ColaboradoresPage.corTextoPrincipal,
        ),
        decoration: InputDecoration(
          hintText: 'Pesquisar nome, código, unidade, tipo ou status...',
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: ColaboradoresPage.verdePoty,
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

class _ItensPorPaginaCard extends StatelessWidget {
  final ColaboradoresController controller;

  const _ItensPorPaginaCard({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Container(
        padding: const EdgeInsets.all(18),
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
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Itens por página',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: ColaboradoresPage.corTextoPrincipal,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: DropdownButton<int>(
                value: controller.itensPorPagina.value,
                underline: const SizedBox.shrink(),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                ),
                style: const TextStyle(
                  color: ColaboradoresPage.corTextoPrincipal,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
                items: const [
                  DropdownMenuItem(value: 20, child: Text('20')),
                  DropdownMenuItem(value: 50, child: Text('50')),
                  DropdownMenuItem(value: 100, child: Text('100')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    controller.alterarItensPorPagina(value);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColaboradoresPainel extends StatelessWidget {
  final List<ColaboradorModel> colaboradores;
  final ColaboradoresController controller;
  final bool isDesktop;
  final bool mostrarContainer;

  const _ColaboradoresPainel({
    required this.colaboradores,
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
                  color: ColaboradoresPage.verdePoty.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.badge_rounded,
                  color: ColaboradoresPage.verdePoty,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(
                      () => Text(
                    '${controller.colaboradoresFiltrados.length} colaborador(es)',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: ColaboradoresPage.corTextoPrincipal,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],

        if (colaboradores.isEmpty)
          _EstadoVazio(controller: controller)
        else if (isDesktop)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: colaboradores.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 150,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, index) {
              return _ColaboradorCard(
                colaborador: colaboradores[index],
                controller: controller,
              );
            },
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: colaboradores.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _ColaboradorCard(
                colaborador: colaboradores[index],
                controller: controller,
              );
            },
          ),

        const SizedBox(height: 18),
        _PaginacaoColaboradores(controller: controller),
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

class _ColaboradorCard extends StatelessWidget {
  final ColaboradorModel colaborador;
  final ColaboradoresController controller;

  const _ColaboradorCard({
    required this.colaborador,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final ativo = colaborador.status;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => controller.abrirDetalhes(colaborador),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ativo ? Colors.white : const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: ativo
                  ? ColaboradoresPage.verdePoty.withOpacity(0.12)
                  : Colors.grey.shade200,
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
                  color: ativo
                      ? ColaboradoresPage.verdePoty.withOpacity(0.1)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  Icons.badge_rounded,
                  color: ativo
                      ? ColaboradoresPage.verdePoty
                      : Colors.grey.shade400,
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
                      colaborador.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        height: 1.15,
                        color: ColaboradoresPage.corTextoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Cód: ${colaborador.codigoAlternativo ?? '-'} • Unid. ${colaborador.unidadeId}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      colaborador.tipoDescricao ?? 'Sem tipo',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ColaboradoresPage.verdePoty.withOpacity(0.85),
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: ativo
                      ? ColaboradoresPage.verdePoty.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  ativo ? 'Ativo' : 'Inativo',
                  style: TextStyle(
                    color: ativo ? ColaboradoresPage.verdePoty : Colors.red,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  final ColaboradoresController controller;

  const _EstadoVazio({
    required this.controller,
  });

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
              Icons.people_outline_rounded,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              controller.termoPesquisa.value.isEmpty
                  ? 'Nenhum colaborador encontrado.'
                  : 'Sem resultados para a pesquisa.',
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

class _PaginacaoColaboradores extends StatelessWidget {
  final ColaboradoresController controller;

  const _PaginacaoColaboradores({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            _BotaoPagina(
              icon: Icons.chevron_left_rounded,
              onPressed: controller.paginaAtual.value > 1
                  ? controller.paginaAnterior
                  : null,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${controller.colaboradoresFiltrados.length} registro(s)',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Página ${controller.paginaAtual.value} de ${controller.totalPaginas}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: ColaboradoresPage.corTextoPrincipal,
                    ),
                  ),
                ],
              ),
            ),
            _BotaoPagina(
              icon: Icons.chevron_right_rounded,
              onPressed: controller.paginaAtual.value < controller.totalPaginas
                  ? controller.proximaPagina
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _BotaoPagina extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _BotaoPagina({
    required this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return Material(
      color: enabled
          ? ColaboradoresPage.verdePoty.withOpacity(0.1)
          : Colors.grey.shade100,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(
            icon,
            color: enabled
                ? ColaboradoresPage.verdePoty
                : Colors.grey.shade400,
            size: 24,
          ),
        ),
      ),
    );
  }
}