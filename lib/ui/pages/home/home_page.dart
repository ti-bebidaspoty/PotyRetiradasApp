import 'package:potyretiradasapp/ui/widgets/ano_mes_picker_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/ui/pages/home/home_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const vermelhoSair = Color(0xFFE53935);
  static const fundoTela = Color(0xFFF6F7F9);
  static const fundoSelecionado = Color(0xFFE8F5E9);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const azul = Color(0xFF2563EB);
  static const laranja = Color(0xFFF59E0B);
  static const verdeClaro = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: fundoTela,
          drawer: isDesktop ? null : _HomeDrawer(controller: controller),
          appBar: isDesktop
              ? null
              : AppBar(
            title: const Text(
              'Poty Retiradas',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
                fontSize: 22,
              ),
            ),
            centerTitle: false,
            backgroundColor: fundoTela,
            foregroundColor: corTextoPrincipal,
            elevation: 0,
            scrolledUnderElevation: 0,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    onPressed: controller.carregarResumoAnoMesAtual,
                    icon: const Icon(Icons.refresh_rounded),
                    color: verdePoty,
                    tooltip: 'Atualizar dados',
                  ),
                ),
              ),
            ],
          ),
          body: isDesktop
              ? Row(
            children: [
              _DesktopSidebar(controller: controller),
              Expanded(
                child: _HomeContent(
                  controller: controller,
                  isDesktop: true,
                ),
              ),
            ],
          )
              : _HomeContent(
            controller: controller,
            isDesktop: false,
          ),
        );
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.controller,
    required this.isDesktop,
  });

  final HomeController controller;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: HomePage.verdePoty,
      onRefresh: controller.atualizarHome,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 36 : 20,
          vertical: isDesktop ? 30 : 10,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDesktop) ...[
                  _DesktopTopBar(controller: controller),
                  const SizedBox(height: 30),
                ],

                Obx(
                      () => _WelcomeHeader(
                    userName: controller.nomeUsuario.value,
                    isDesktop: isDesktop,
                  ),
                ),

                const SizedBox(height: 24),

                _QuickActions(
                  controller: controller,
                  isDesktop: isDesktop,
                ),

                const SizedBox(height: 24),

                _ResumoRetiradasMesCard(
                  controller: controller,
                  isDesktop: isDesktop,
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  const _DesktopTopBar({
    required this.controller,
  });

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Dashboard',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: HomePage.corTextoPrincipal,
              letterSpacing: -0.8,
            ),
          ),
        ),
        Obx(
              () => Text(
            controller.anoMesAtualFormatado,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: controller.carregarResumoAnoMesAtual,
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
                    color: HomePage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: HomePage.verdePoty,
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

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({
    required this.userName,
    required this.isDesktop,
  });

  final String userName;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 30 : 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HomePage.verdePoty,
            HomePage.verdeEscuro,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: HomePage.verdePoty.withOpacity(0.16),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: isDesktop ? 76 : 64,
            height: isDesktop ? 76 : 64,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Image.asset(
              'assets/images/logos/logo.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Olá, $userName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isDesktop ? 30 : 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Bem-vindo de volta ao painel de retiradas',
                  style: TextStyle(
                    fontSize: isDesktop ? 15 : 13,
                    color: Colors.white.withOpacity(0.88),
                    fontWeight: FontWeight.w600,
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

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.controller,
    required this.isDesktop,
  });

  final HomeController controller;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionCardData(
        title: 'Nova Retirada',
        subtitle: 'Registrar nova saída',
        icon: Icons.add_circle_outline_rounded,
        color: HomePage.verdePoty,
        onTap: controller.irParaNovaRetirada,
      ),
      _ActionCardData(
        title: 'Histórico',
        subtitle: 'Consultar retiradas',
        icon: Icons.history_rounded,
        color: HomePage.azul,
        onTap: controller.irParaHistoricoRetiradas,
      ),
      _ActionCardData(
        title: 'Produtos',
        subtitle: 'Gerenciar produtos',
        icon: Icons.inventory_2_outlined,
        color: HomePage.verdeClaro,
        onTap: controller.irParaProdutos,
      ),
      _ActionCardData(
        title: 'Configurações',
        subtitle: 'Mensais e limites',
        icon: Icons.settings_outlined,
        color: HomePage.laranja,
        onTap: controller.irParaConfiguracoesMensais,
      ),
    ];

    if (isDesktop) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: actions.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisExtent: 150,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemBuilder: (context, index) {
          final action = actions[index];

          return _ActionCard(
            title: action.title,
            subtitle: action.subtitle,
            icon: action.icon,
            color: action.color,
            onTap: action.onTap,
          );
        },
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 138,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemBuilder: (context, index) {
        final action = actions[index];

        return _ActionCard(
          title: action.title,
          subtitle: action.subtitle,
          icon: action.icon,
          color: action.color,
          onTap: action.onTap,
        );
      },
    );
  }
}

class _ActionCardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.06),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: HomePage.corTextoPrincipal,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResumoRetiradasMesCard extends StatelessWidget {
  const _ResumoRetiradasMesCard({
    required this.controller,
    required this.isDesktop,
  });

  final HomeController controller;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Obx(
          () {
        if (controller.carregandoResumo.value) {
          return Container(
            height: 280,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: HomePage.verdePoty,
                strokeWidth: 3,
              ),
            ),
          );
        }

        final resumoProdutos = controller.resumoProdutosMes;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 22,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(isDesktop ? 28 : 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ResumoHeader(controller: controller),
                const SizedBox(height: 24),

                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _ResumoNumeros(controller: controller),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 3,
                        child: _ProdutosResumoList(
                          resumoProdutos: resumoProdutos,
                          controller: controller,
                        ),
                      ),
                    ],
                  )
                else ...[
                  _ResumoNumeros(controller: controller),
                  const SizedBox(height: 26),
                  _ProdutosResumoList(
                    resumoProdutos: resumoProdutos,
                    controller: controller,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ResumoHeader extends StatelessWidget {
  const _ResumoHeader({
    required this.controller,
  });

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: HomePage.verdePoty.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.analytics_rounded,
            color: HomePage.verdePoty,
            size: 25,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Resumo da competência',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: HomePage.corTextoPrincipal,
                ),
              ),
              Text(
                controller.anoMesAtualFormatado,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Selecionar competência',
          color: HomePage.verdePoty,
          icon: const Icon(Icons.calendar_month_rounded),
          onPressed: () async {
            final selecionado = await selecionarCompetencia(
              context, controller.anoMesAtual.value,
            );
            if (selecionado == null || !context.mounted) return;
            await controller.carregarResumoAnoMesAtual(competencia: selecionado);
          },
        ),
      ],
    );
  }
}

class _ResumoNumeros extends StatelessWidget {
  const _ResumoNumeros({
    required this.controller,
  });

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ResumoNumeroBox(
            titulo: 'Retiradas',
            valor: controller.quantidadeRetiradasMes.toString(),
            icon: Icons.receipt_long_rounded,
            color: HomePage.laranja,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _ResumoNumeroBox(
            titulo: 'Pacotes',
            valor: controller.quantidadeTotalItensMes.toString(),
            icon: Icons.inventory_2_rounded,
            color: HomePage.verdeClaro,
          ),
        ),
      ],
    );
  }
}

class _ResumoNumeroBox extends StatelessWidget {
  const _ResumoNumeroBox({
    required this.titulo,
    required this.valor,
    required this.icon,
    required this.color,
  });

  final String titulo;
  final String valor;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 118,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const Spacer(),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              color: HomePage.corTextoPrincipal,
            ),
          ),
          Text(
            titulo,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProdutosResumoList extends StatelessWidget {
  const _ProdutosResumoList({
    required this.resumoProdutos,
    required this.controller,
  });

  final List resumoProdutos;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    if (resumoProdutos.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          children: [
            Icon(
              Icons.inbox_outlined,
              color: Colors.grey.shade400,
              size: 34,
            ),
            const SizedBox(height: 8),
            Text(
              'Nenhuma retirada registrada.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Destaques por Produto',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: HomePage.corTextoPrincipal,
          ),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: resumoProdutos.length,
          separatorBuilder: (_, __) =>
          const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final produto = resumoProdutos[index];

            return _ProdutoListItem(
              nome:
              produto.produtoDescricao ??
                  produto.produtoId,
              quantidadePacotes:
              produto.quantidadeTotal,
              quantidadeUnidades:
              controller.quantidadeTotalUnidadesProduto(
                produto,
              ),
              unidadesPorPacote:
              controller.unidadesPorPacoteProduto(
                produto,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ProdutoListItem extends StatelessWidget {
  const _ProdutoListItem({
    required this.nome,
    required this.quantidadePacotes,
    required this.quantidadeUnidades,
    required this.unidadesPorPacote,
  });

  final String nome;
  final int quantidadePacotes;
  final int quantidadeUnidades;
  final int unidadesPorPacote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade100,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Ícone
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.local_drink_outlined,
              color: HomePage.verdePoty,
              size: 21,
            ),
          ),

          const SizedBox(width: 12),

          // Nome + composição do pacote
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: HomePage.corTextoPrincipal,
                    fontSize: 14,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '1 pacote = $unidadesPorPacote unidades',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Quantidades
          Column(
            crossAxisAlignment:
            CrossAxisAlignment.end,
            children: [
              // Pacotes
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: HomePage.verdePoty
                      .withOpacity(0.10),
                  borderRadius:
                  BorderRadius.circular(9),
                ),
                child: Text(
                  '$quantidadePacotes pct',
                  style: const TextStyle(
                    color: HomePage.verdePoty,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),

              const SizedBox(height: 5),

              // Unidades
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: HomePage.azul
                      .withOpacity(0.10),
                  borderRadius:
                  BorderRadius.circular(9),
                ),
                child: Text(
                  '$quantidadeUnidades un',
                  style: const TextStyle(
                    color: HomePage.azul,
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

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.controller,
  });

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 292,
      height: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Column(
        children: [
          _SidebarHeader(controller: controller),
          const SizedBox(height: 24),
          Expanded(
            child: _MenuList(controller: controller),
          ),
          _LogoutButton(controller: controller),
        ],
      ),
    );
  }
}

class _HomeDrawer extends StatelessWidget {
  const _HomeDrawer({
    required this.controller,
  });

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.86,
      backgroundColor: Colors.white,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _SidebarHeader(controller: controller),
            const SizedBox(height: 10),
            Expanded(
              child: _MenuList(controller: controller),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: _LogoutButton(controller: controller),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader({
    required this.controller,
  });

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: HomePage.verdePoty.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/logos/logo.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Obx(
                  () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.nomeUsuario.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: HomePage.corTextoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    controller.administrador.value
                        ? 'Administrador'
                        : 'Painel de Controle',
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
        ],
      ),
    );
  }
}

class _MenuList extends StatelessWidget {
  const _MenuList({
    required this.controller,
  });

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      physics: const BouncingScrollPhysics(),
      children: [
        _DrawerItem(
          title: 'Dashboard',
          icon: Icons.home_rounded,
          selected: true,
          onTap: controller.irParaHome,
        ),
        _DrawerItem(
          title: 'Nova retirada',
          icon: Icons.add_circle_outline_rounded,
          onTap: controller.irParaNovaRetirada,
        ),
        _DrawerItem(
          title: 'Histórico',
          icon: Icons.history_rounded,
          onTap: controller.irParaHistoricoRetiradas,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          child: Divider(),
        ),
        _DrawerItem(
          title: 'Unidades',
          icon: Icons.business_rounded,
          onTap: controller.irParaUnidades,
        ),
        _DrawerItem(
          title: 'Colaboradores',
          icon: Icons.people_alt_rounded,
          onTap: controller.irParaColaboradores,
        ),
        _DrawerItem(
          title: 'Tipos de Colaboradores',
          icon: Icons.category_outlined,
          onTap: controller.irParaTipos,
        ),
        _DrawerItem(
          title: 'Produtos',
          icon: Icons.inventory_2_outlined,
          onTap: controller.irParaProdutos,
        ),
        _DrawerItem(
          title: 'Configurações',
          icon: Icons.settings_outlined,
          onTap: controller.irParaConfiguracoesMensais,
        ),
        Obx(
              () => controller.administrador.value
              ? _DrawerItem(
            title: 'Usuários',
            icon: Icons.admin_panel_settings_outlined,
            onTap: controller.irParaUsuarios,
          )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.title,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? HomePage.verdePoty : Colors.grey.shade700;

    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: selected ? HomePage.fundoSelecionado : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight:
                      selected ? FontWeight.w900 : FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({
    required this.controller,
  });

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.red.shade50,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: controller.sair,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.logout_rounded,
                color: HomePage.vermelhoSair,
                size: 21,
              ),
              SizedBox(width: 10),
              Text(
                'Sair da Conta',
                style: TextStyle(
                  color: HomePage.vermelhoSair,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}