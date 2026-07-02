import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/ui/pages/tipos/tipos_controller.dart';

class TipoFormPage extends StatelessWidget {
  const TipoFormPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TiposController>();

    return Obx(() {
      final tipoSelecionado = controller.tipoSelecionado.value;
      final visualizacao = controller.somenteVisualizacao.value;
      final criando = tipoSelecionado == null;

      final titulo = criando
          ? 'Novo Tipo'
          : visualizacao
          ? 'Detalhes do Tipo'
          : 'Editar Tipo';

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
        ? 'Cadastre um novo tipo de colaborador e seu limite de retirada.'
        : visualizacao
        ? 'Consulte as informações cadastradas do tipo.'
        : 'Altere as informações do tipo selecionado.';

    return Row(
      children: [
        IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
          color: TipoFormPage.corTextoPrincipal,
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
                  color: TipoFormPage.corTextoPrincipal,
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
  final TiposController controller;
  final bool visualizacao;

  const _FormCard({
    required this.controller,
    required this.visualizacao,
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
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _CustomTextField(
                        controller: controller.descricaoController,
                        enabled: !visualizacao,
                        label: 'Descrição',
                        hint: 'Ex: Administrativo',
                        icon: Icons.category_outlined,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),
                    const SizedBox(width: 18),
                    SizedBox(
                      width: 230,
                      child: _CustomTextField(
                        controller: controller.quantidadeRetiradaController,
                        enabled: !visualizacao,
                        label: 'Quantidade retirada',
                        hint: 'Ex: 1',
                        icon: Icons.format_list_numbered_rounded,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _CustomTextField(
                    controller: controller.descricaoController,
                    enabled: !visualizacao,
                    label: 'Descrição',
                    hint: 'Ex: Administrativo',
                    icon: Icons.category_outlined,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 18),
                  _CustomTextField(
                    controller: controller.quantidadeRetiradaController,
                    enabled: !visualizacao,
                    label: 'Quantidade retirada',
                    hint: 'Ex: 1',
                    icon: Icons.format_list_numbered_rounded,
                    keyboardType: TextInputType.number,
                  ),
                ],
              );
            },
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
            color: TipoFormPage.verdePoty.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.category_rounded,
            color: TipoFormPage.verdePoty,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informações do Tipo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: TipoFormPage.corTextoPrincipal,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Defina a descrição e a quantidade padrão de retirada.',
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
  final TiposController controller;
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
                color: TipoFormPage.verdePoty.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: ElevatedButton(
          onPressed: controller.salvando.value ? null : controller.salvar,
          style: ElevatedButton.styleFrom(
            backgroundColor: TipoFormPage.verdePoty,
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
                criando ? Icons.add_task_rounded : Icons.save_rounded,
              ),
              const SizedBox(width: 12),
              Text(
                criando ? 'Criar Tipo' : 'Salvar Alterações',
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
              'Você está visualizando este registro. Apenas administradores podem criar ou editar tipos.',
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
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  const _CustomTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.hint,
    this.enabled = true,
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
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: TipoFormPage.corTextoPrincipal,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w600,
            ),
            prefixIcon: Icon(
              icon,
              color: TipoFormPage.verdePoty,
              size: 22,
            ),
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
                color: TipoFormPage.verdePoty.withOpacity(0.14),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: TipoFormPage.verdePoty,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}