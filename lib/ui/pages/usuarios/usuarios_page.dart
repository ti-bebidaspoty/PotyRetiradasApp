import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:potyretiradasapp/data/models/usuario_model.dart';
import 'package:potyretiradasapp/ui/pages/usuarios/usuarios_controller.dart';

class UsuariosPage extends StatelessWidget {
  const UsuariosPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UsuariosController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: corFundo,
          appBar: AppBar(
            title: kIsWeb
                ? null
                : const Text(
              'Usuários',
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
              icon: const Icon(Icons.person_add_rounded),
              label: const Text(
                'Novo Usuário',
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

            return _UsuariosContent(
              controller: controller,
              isDesktop: isDesktop,
            );
          }),
        );
      },
    );
  }
}

class _UsuariosContent extends StatelessWidget {
  final UsuariosController controller;
  final bool isDesktop;

  const _UsuariosContent({
    required this.controller,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: UsuariosPage.verdePoty,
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
              final usuarios = controller.usuariosFiltrados;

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
                              _ResumoUsuariosCard(controller: controller),
                              const SizedBox(height: 20),
                              _PesquisaUsuariosCard(controller: controller),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _UsuariosPainel(
                            usuarios: usuarios,
                            controller: controller,
                            isDesktop: true,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _ResumoUsuariosCard(controller: controller),
                    const SizedBox(height: 20),
                    _PesquisaUsuariosCard(controller: controller),
                    const SizedBox(height: 16),
                    _UsuariosPainel(
                      usuarios: usuarios,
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
  final UsuariosController controller;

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
                'Usuários',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: UsuariosPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Consulte, cadastre e gerencie usuários, unidades e permissões de acesso.',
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
                    color: UsuariosPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: UsuariosPage.verdePoty,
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
            label: const Text('Novo Usuário'),
            style: ElevatedButton.styleFrom(
              backgroundColor: UsuariosPage.verdePoty,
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

class _ResumoUsuariosCard extends StatelessWidget {
  final UsuariosController controller;

  const _ResumoUsuariosCard({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.usuarios.length;
      final filtrados = controller.usuariosFiltrados.length;
      final ativos = controller.usuarios.where((usuario) => usuario.status).length;
      final administradores = controller.usuarios
          .where((usuario) => usuario.administrador)
          .length;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              UsuariosPage.verdePoty,
              UsuariosPage.verdeEscuro,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: UsuariosPage.verdePoty.withOpacity(0.22),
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
                    'Resumo de Usuários',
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
                    titulo: 'Usuários',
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
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _ResumoBox(
                    titulo: 'Admins',
                    valor: administradores.toString(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResumoBox(
                    titulo: 'Inativos',
                    valor: (total - ativos).toString(),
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

class _PesquisaUsuariosCard extends StatelessWidget {
  final UsuariosController controller;

  const _PesquisaUsuariosCard({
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
          color: UsuariosPage.corTextoPrincipal,
        ),
        decoration: InputDecoration(
          hintText: 'Pesquisar por nome, usuário ou unidade...',
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: UsuariosPage.verdePoty,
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

class _UsuariosPainel extends StatelessWidget {
  final List<UsuarioModel> usuarios;
  final UsuariosController controller;
  final bool isDesktop;
  final bool mostrarContainer;

  const _UsuariosPainel({
    required this.usuarios,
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
                  color: UsuariosPage.verdePoty.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.people_alt_outlined,
                  color: UsuariosPage.verdePoty,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${usuarios.length} usuário(s) encontrado(s)',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: UsuariosPage.corTextoPrincipal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        if (usuarios.isEmpty)
          _EstadoVazio(controller: controller)
        else if (isDesktop)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: usuarios.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 132,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, index) {
              return _UsuarioCard(
                usuario: usuarios[index],
                controller: controller,
              );
            },
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: usuarios.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _UsuarioCard(
                usuario: usuarios[index],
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

class _UsuarioCard extends StatelessWidget {
  final UsuarioModel usuario;
  final UsuariosController controller;

  const _UsuarioCard({
    required this.usuario,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final unidadeTexto = controller.obterDescricaoUnidade(usuario.unidadeId);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => controller.abrirDetalhes(usuario),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: usuario.status
                  ? UsuariosPage.verdePoty.withOpacity(0.12)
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
                  color: usuario.status
                      ? UsuariosPage.verdePoty.withOpacity(0.1)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  usuario.administrador
                      ? Icons.admin_panel_settings_rounded
                      : Icons.person_rounded,
                  color: usuario.status
                      ? UsuariosPage.verdePoty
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
                      usuario.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        color: UsuariosPage.corTextoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      usuario.usuario,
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
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _StatusBadge(
                          texto: usuario.status ? 'Ativo' : 'Inativo',
                          ativo: usuario.status,
                        ),
                        _TipoUsuarioBadge(
                          texto: usuario.administrador ? 'Administrador' : 'Usuário',
                        ),
                        if (unidadeTexto.isNotEmpty)
                          _UnidadeBadge(texto: unidadeTexto),
                      ],
                    ),
                  ],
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

class _StatusBadge extends StatelessWidget {
  final String texto;
  final bool ativo;

  const _StatusBadge({
    required this.texto,
    required this.ativo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: ativo
            ? UsuariosPage.verdePoty.withOpacity(0.1)
            : Colors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: ativo ? UsuariosPage.verdePoty : Colors.red.shade700,
          fontWeight: FontWeight.w900,
          fontSize: 10.5,
        ),
      ),
    );
  }
}

class _TipoUsuarioBadge extends StatelessWidget {
  final String texto;

  const _TipoUsuarioBadge({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w800,
          fontSize: 10.5,
        ),
      ),
    );
  }
}

class _UnidadeBadge extends StatelessWidget {
  final String texto;

  const _UnidadeBadge({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 170),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: UsuariosPage.verdePoty.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        texto,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: UsuariosPage.verdePoty,
          fontWeight: FontWeight.w800,
          fontSize: 10.5,
        ),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  final UsuariosController controller;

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
              Icons.people_alt_outlined,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              controller.termoPesquisa.value.isEmpty
                  ? 'Nenhum usuário encontrado.'
                  : 'Nenhum usuário encontrado para a pesquisa.',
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
