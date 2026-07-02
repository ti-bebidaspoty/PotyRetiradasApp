import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/unidade_model.dart';
import 'package:potyretiradasapp/ui/pages/usuarios/usuarios_controller.dart';

class UsuarioFormPage extends StatelessWidget {
  const UsuarioFormPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UsuariosController>();

    return Obx(() {
      final usuarioSelecionado = controller.usuarioSelecionado.value;
      final visualizacao = controller.somenteVisualizacao.value;
      final criando = usuarioSelecionado == null;
      final unidadeTexto = _obterTextoUnidade(controller);

      final titulo = criando
          ? 'Novo Usuário'
          : visualizacao
          ? 'Detalhes do Usuário'
          : 'Editar Usuário';

      return LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          return Scaffold(
            backgroundColor: corFundo,
            appBar: isDesktop
                ? null
                : AppBar(
              title: Text(
                titulo,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              backgroundColor: corFundo,
              foregroundColor: corTextoPrincipal,
              elevation: 0,
              centerTitle: false,
            ),
            body: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 36 : 20,
                vertical: isDesktop ? 30 : 12,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isDesktop) ...[
                        _DesktopFormTopBar(
                          title: titulo,
                          visualizacao: visualizacao,
                          criando: criando,
                        ),
                        const SizedBox(height: 28),
                      ],

                      _FormCard(
                        controller: controller,
                        visualizacao: visualizacao,
                        criando: criando,
                        unidadeTexto: unidadeTexto,
                      ),

                      const SizedBox(height: 28),

                      if (!visualizacao)
                        _SalvarButton(
                          controller: controller,
                          criando: criando,
                        ),

                      if (visualizacao) const _VisualizacaoAviso(),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  String _obterTextoUnidade(UsuariosController controller) {
    final unidadeId = controller.unidadeSelecionadaId.value;

    if (unidadeId == null) {
      return '';
    }

    final unidades = controller.unidades.where(
          (unidade) => unidade.unidadeId == unidadeId,
    );

    if (unidades.isEmpty) {
      return 'Unidade $unidadeId';
    }

    return unidades.first.descricao;
  }
}

class _DesktopFormTopBar extends StatelessWidget {
  final String title;
  final bool visualizacao;
  final bool criando;

  const _DesktopFormTopBar({
    required this.title,
    required this.visualizacao,
    required this.criando,
  });

  @override
  Widget build(BuildContext context) {
    final subtitulo = criando
        ? 'Cadastre um novo usuário, defina a unidade e as permissões de acesso.'
        : visualizacao
        ? 'Consulte as informações cadastradas do usuário.'
        : 'Altere as informações, permissões e unidade do usuário selecionado.';

    return Row(
      children: [
        IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
          color: UsuarioFormPage.corTextoPrincipal,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.grey.shade200),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: UsuarioFormPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitulo,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FormCard extends StatelessWidget {
  final UsuariosController controller;
  final bool visualizacao;
  final bool criando;
  final String unidadeTexto;

  const _FormCard({
    required this.controller,
    required this.visualizacao,
    required this.criando,
    required this.unidadeTexto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _FormSectionHeader(),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 650;

              if (isWide) {
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: _CustomTextField(
                            controller: controller.nomeController,
                            enabled: !visualizacao,
                            label: 'Nome Completo',
                            hint: 'Ex: João da Silva',
                            icon: Icons.person_rounded,
                            textCapitalization: TextCapitalization.words,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: _CustomTextField(
                            controller: controller.usuarioController,
                            enabled: !visualizacao,
                            label: 'Login / Usuário',
                            hint: 'Ex: joao.silva',
                            icon: Icons.alternate_email_rounded,
                            keyboardType: TextInputType.emailAddress,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!visualizacao) ...[
                          Expanded(
                            child: Obx(
                                  () => _CustomTextField(
                                controller: controller.senhaController,
                                label: criando
                                    ? 'Senha'
                                    : 'Nova Senha (opcional)',
                                hint: 'Digite a senha',
                                icon: Icons.lock_rounded,
                                obscureText: !controller.senhaVisivel.value,
                                suffixIcon: IconButton(
                                  onPressed: controller.alternarSenhaVisivel,
                                  icon: Icon(
                                    controller.senhaVisivel.value
                                        ? Icons.visibility_off_rounded
                                        : Icons.visibility_rounded,
                                    color: Colors.grey,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 18),
                        ],
                        Expanded(
                          child: Obx(
                                () => _ActionField(
                              label: 'Unidade',
                              value: unidadeTexto,
                              placeholder: controller.carregandoUnidades.value
                                  ? 'Carregando unidades...'
                                  : 'Selecionar unidade',
                              icon: Icons.business_rounded,
                              suffixIcon: Icons.search_rounded,
                              enabled: !visualizacao &&
                                  !controller.carregandoUnidades.value,
                              onTap: () => _abrirSeletorUnidade(
                                context,
                                controller,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _CustomTextField(
                    controller: controller.nomeController,
                    enabled: !visualizacao,
                    label: 'Nome Completo',
                    hint: 'Ex: João da Silva',
                    icon: Icons.person_rounded,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 18),
                  _CustomTextField(
                    controller: controller.usuarioController,
                    enabled: !visualizacao,
                    label: 'Login / Usuário',
                    hint: 'Ex: joao.silva',
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  if (!visualizacao) ...[
                    const SizedBox(height: 18),
                    Obx(
                          () => _CustomTextField(
                        controller: controller.senhaController,
                        label: criando ? 'Senha' : 'Nova Senha (opcional)',
                        hint: 'Digite a senha',
                        icon: Icons.lock_rounded,
                        obscureText: !controller.senhaVisivel.value,
                        suffixIcon: IconButton(
                          onPressed: controller.alternarSenhaVisivel,
                          icon: Icon(
                            controller.senhaVisivel.value
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Obx(
                        () => _ActionField(
                      label: 'Unidade',
                      value: unidadeTexto,
                      placeholder: controller.carregandoUnidades.value
                          ? 'Carregando unidades...'
                          : 'Selecionar unidade',
                      icon: Icons.business_rounded,
                      suffixIcon: Icons.search_rounded,
                      enabled:
                      !visualizacao && !controller.carregandoUnidades.value,
                      onTap: () => _abrirSeletorUnidade(context, controller),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Obx(
                () => _PermissoesCard(
              administrador: controller.usuarioAdministrador.value,
              ativo: controller.usuarioAtivo.value,
              enabled: !visualizacao,
              onAdministradorChanged: (value) {
                controller.usuarioAdministrador.value = value;
              },
              onAtivoChanged: (value) {
                controller.usuarioAtivo.value = value;
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSectionHeader extends StatelessWidget {
  const _FormSectionHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: UsuarioFormPage.verdePoty.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.manage_accounts_rounded,
            color: UsuarioFormPage.verdePoty,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informações de Acesso',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: UsuarioFormPage.corTextoPrincipal,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Cadastre login, unidade e permissões do usuário.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SalvarButton extends StatelessWidget {
  final UsuariosController controller;
  final bool criando;

  const _SalvarButton({
    required this.controller,
    required this.criando,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Container(
        height: 58,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            if (!controller.salvando.value)
              BoxShadow(
                color: UsuarioFormPage.verdePoty.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: ElevatedButton(
          onPressed: controller.salvando.value ? null : controller.salvar,
          style: ElevatedButton.styleFrom(
            backgroundColor: UsuarioFormPage.verdePoty,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.shade300,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            elevation: 0,
          ),
          child: controller.salvando.value
              ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Colors.white,
            ),
          )
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                criando
                    ? Icons.person_add_rounded
                    : Icons.save_rounded,
              ),
              const SizedBox(width: 12),
              Text(
                criando ? 'Criar Usuário' : 'Salvar Alterações',
                style: const TextStyle(
                  fontSize: 17,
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

class _VisualizacaoAviso extends StatelessWidget {
  const _VisualizacaoAviso();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Colors.blue.shade700,
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              'Você está visualizando este registro. Apenas administradores podem criar ou editar usuários.',
              style: TextStyle(
                color: Color(0xFF1E40AF),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData icon;
  final bool enabled;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  const _CustomTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.hint,
    this.enabled = true,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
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
        TextField(
          controller: controller,
          enabled: enabled,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: UsuarioFormPage.corTextoPrincipal,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w600,
            ),
            prefixIcon: Icon(
              icon,
              color: UsuarioFormPage.verdePoty,
              size: 22,
            ),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: enabled ? const Color(0xFFF9FAFB) : Colors.grey.shade100,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: UsuarioFormPage.verdePoty.withOpacity(0.14),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: UsuarioFormPage.verdePoty,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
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
                      ? UsuarioFormPage.verdePoty.withOpacity(0.14)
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
                          ? UsuarioFormPage.verdePoty.withOpacity(0.10)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      size: 21,
                      color: enabled
                          ? UsuarioFormPage.verdePoty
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
                            ? UsuarioFormPage.corTextoPrincipal
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    suffixIcon,
                    size: 22,
                    color: enabled
                        ? UsuarioFormPage.verdePoty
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

class _PermissoesCard extends StatelessWidget {
  final bool administrador;
  final bool ativo;
  final bool enabled;
  final ValueChanged<bool> onAdministradorChanged;
  final ValueChanged<bool> onAtivoChanged;

  const _PermissoesCard({
    required this.administrador,
    required this.ativo,
    required this.enabled,
    required this.onAdministradorChanged,
    required this.onAtivoChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          SwitchListTile(
            value: administrador,
            onChanged: enabled ? onAdministradorChanged : null,
            title: const Text(
              'Administrador',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: UsuarioFormPage.corTextoPrincipal,
              ),
            ),
            subtitle: Text(
              administrador
                  ? 'Usuário possui permissões administrativas.'
                  : 'Usuário sem permissões administrativas.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
            activeColor: UsuarioFormPage.verdePoty,
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: administrador
                    ? UsuarioFormPage.verdePoty.withOpacity(0.1)
                    : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.admin_panel_settings_rounded,
                color: administrador
                    ? UsuarioFormPage.verdePoty
                    : Colors.grey.shade400,
                size: 20,
              ),
            ),
          ),
          const Divider(height: 1, indent: 56),
          SwitchListTile(
            value: ativo,
            onChanged: enabled ? onAtivoChanged : null,
            title: const Text(
              'Usuário Ativo',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: UsuarioFormPage.corTextoPrincipal,
              ),
            ),
            subtitle: Text(
              ativo ? 'Este usuário está ativo.' : 'Este usuário está inativo.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
            activeColor: UsuarioFormPage.verdePoty,
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ativo
                    ? UsuarioFormPage.verdePoty.withOpacity(0.1)
                    : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(
                ativo ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: ativo
                    ? UsuarioFormPage.verdePoty
                    : Colors.grey.shade400,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _abrirSeletorUnidade(
    BuildContext context,
    UsuariosController controller,
    ) async {
  final unidadeSelecionada = await showModalBottomSheet<UnidadeModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return _UnidadePickerBottomSheet(
        unidades: controller.unidades.toList(),
        unidadeSelecionadaId: controller.unidadeSelecionadaId.value,
      );
    },
  );

  if (unidadeSelecionada == null) {
    return;
  }

  controller.unidadeSelecionadaId.value = unidadeSelecionada.unidadeId;
}

class _UnidadePickerBottomSheet extends StatefulWidget {
  final List<UnidadeModel> unidades;
  final int? unidadeSelecionadaId;

  const _UnidadePickerBottomSheet({
    required this.unidades,
    required this.unidadeSelecionadaId,
  });

  @override
  State<_UnidadePickerBottomSheet> createState() =>
      _UnidadePickerBottomSheetState();
}

class _UnidadePickerBottomSheetState extends State<_UnidadePickerBottomSheet> {
  final pesquisaController = TextEditingController();
  String termo = '';

  @override
  void dispose() {
    pesquisaController.dispose();
    super.dispose();
  }

  List<UnidadeModel> get unidadesFiltradas {
    final pesquisa = termo.trim().toLowerCase();

    if (pesquisa.isEmpty) {
      return widget.unidades;
    }

    return widget.unidades.where((unidade) {
      return unidade.unidadeId.toString().contains(pesquisa) ||
          unidade.descricao.toLowerCase().contains(pesquisa);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final unidades = unidadesFiltradas;

    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(12),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.82,
              maxWidth: 620,
            ),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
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
                        color: UsuarioFormPage.verdePoty.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.business_rounded,
                        color: UsuarioFormPage.verdePoty,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Selecionar Unidade',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: UsuarioFormPage.corTextoPrincipal,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: pesquisaController,
                  autofocus: true,
                  onChanged: (value) {
                    setState(() {
                      termo = value;
                    });
                  },
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: UsuarioFormPage.corTextoPrincipal,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Pesquisar unidade...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: UsuarioFormPage.verdePoty,
                    ),
                    suffixIcon: termo.isNotEmpty
                        ? IconButton(
                      onPressed: () {
                        pesquisaController.clear();
                        setState(() {
                          termo = '';
                        });
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: UsuarioFormPage.verdePoty,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: unidades.isEmpty
                      ? Center(
                    child: Text(
                      'Nenhuma unidade encontrada.',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                      : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: unidades.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final unidade = unidades[index];
                      final selecionada =
                          unidade.unidadeId == widget.unidadeSelecionadaId;

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pop(unidade);
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Ink(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: selecionada
                                  ? UsuarioFormPage.verdePoty
                                  .withOpacity(0.10)
                                  : const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selecionada
                                    ? UsuarioFormPage.verdePoty
                                    : Colors.grey.shade200,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: selecionada
                                        ? UsuarioFormPage.verdePoty
                                        : UsuarioFormPage.verdePoty
                                        .withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.business_rounded,
                                    color: selecionada
                                        ? Colors.white
                                        : UsuarioFormPage.verdePoty,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        unidade.descricao,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: UsuarioFormPage
                                              .corTextoPrincipal,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Código: ${unidade.unidadeId}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (selecionada)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: UsuarioFormPage.verdePoty,
                                  )
                                else
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: Colors.grey.shade400,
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
            ),
          ),
        ),
      ),
    );
  }
}
