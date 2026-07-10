import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:potyretiradasapp/data/models/unidade_model.dart';
import 'package:potyretiradasapp/ui/pages/unidades/unidades_controller.dart';

class UnidadesPage extends StatelessWidget {
  const UnidadesPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UnidadesController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: corFundo,
          appBar: AppBar(
            title: kIsWeb
                ? null
                : const Text(
              'Unidades',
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
                'Nova Unidade',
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

            return _UnidadesContent(
              controller: controller,
              isDesktop: isDesktop,
            );
          }),
        );
      },
    );
  }
}

class _UnidadesContent extends StatelessWidget {
  final UnidadesController controller;
  final bool isDesktop;

  const _UnidadesContent({
    required this.controller,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: UnidadesPage.verdePoty,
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
              final unidades = controller.unidadesFiltradas;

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
                              _ResumoUnidadesCard(controller: controller),
                              const SizedBox(height: 20),
                              _PesquisaUnidadesCard(controller: controller),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _UnidadesPainel(
                            unidades: unidades,
                            controller: controller,
                            isDesktop: true,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _ResumoUnidadesCard(controller: controller),
                    const SizedBox(height: 20),
                    _PesquisaUnidadesCard(controller: controller),
                    const SizedBox(height: 16),
                    _UnidadesPainel(
                      unidades: unidades,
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
  final UnidadesController controller;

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
                'Unidades',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: UnidadesPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Consulte, cadastre e gerencie as unidades do sistema.',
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
                    color: UnidadesPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: UnidadesPage.verdePoty,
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
            icon: const Icon(Icons.add_business_rounded),
            label: const Text('Nova Unidade'),
            style: ElevatedButton.styleFrom(
              backgroundColor: UnidadesPage.verdePoty,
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

class _ResumoUnidadesCard extends StatelessWidget {
  final UnidadesController controller;

  const _ResumoUnidadesCard({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.unidades.length;
      final ativas = controller.unidades.where((u) => u.status).length;
      final inativas = total - ativas;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              UnidadesPage.verdePoty,
              UnidadesPage.verdeEscuro,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: UnidadesPage.verdePoty.withOpacity(0.22),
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
                  Icons.business_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Resumo de Unidades',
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
                    titulo: 'Ativas',
                    valor: ativas.toString(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResumoBox(
                    titulo: 'Inativas',
                    valor: inativas.toString(),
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

class _PesquisaUnidadesCard extends StatelessWidget {
  final UnidadesController controller;

  const _PesquisaUnidadesCard({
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
          color: UnidadesPage.corTextoPrincipal,
        ),
        decoration: InputDecoration(
          hintText: 'Pesquisar por ID, descrição ou status...',
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: UnidadesPage.verdePoty,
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

class _UnidadesPainel extends StatelessWidget {
  final List<UnidadeModel> unidades;
  final UnidadesController controller;
  final bool isDesktop;
  final bool mostrarContainer;

  const _UnidadesPainel({
    required this.unidades,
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
                  color: UnidadesPage.verdePoty.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: UnidadesPage.verdePoty,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${unidades.length} unidade(s) encontrada(s)',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: UnidadesPage.corTextoPrincipal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        if (unidades.isEmpty)
          _EstadoVazio(controller: controller)
        else if (isDesktop)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: unidades.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 118,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, index) {
              return _UnidadeCard(
                unidade: unidades[index],
                controller: controller,
              );
            },
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: unidades.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _UnidadeCard(
                unidade: unidades[index],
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

class _UnidadeCard extends StatelessWidget {
  final UnidadeModel unidade;
  final UnidadesController controller;

  const _UnidadeCard({
    required this.unidade,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final ativa = unidade.status;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => controller.abrirDetalhes(unidade),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ativa ? Colors.white : const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: ativa
                  ? UnidadesPage.verdePoty.withOpacity(0.12)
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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: ativa
                      ? UnidadesPage.verdePoty.withOpacity(0.1)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  Icons.business_rounded,
                  color: ativa ? UnidadesPage.verdePoty : Colors.grey.shade400,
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
                      unidade.descricao,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        color: UnidadesPage.corTextoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'ID: ${unidade.unidadeId}',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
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
                  color: ativa
                      ? UnidadesPage.verdePoty.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  ativa ? 'Ativa' : 'Inativa',
                  style: TextStyle(
                    color: ativa ? UnidadesPage.verdePoty : Colors.red,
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
  final UnidadesController controller;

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
              Icons.business_outlined,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              controller.termoPesquisa.value.isEmpty
                  ? 'Nenhuma unidade encontrada.'
                  : 'Nenhuma unidade encontrada para a pesquisa.',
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