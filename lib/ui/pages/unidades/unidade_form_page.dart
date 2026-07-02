import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/ui/pages/unidades/unidades_controller.dart';

class UnidadeFormPage extends StatelessWidget {
  const UnidadeFormPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UnidadesController>();

    return Obx(() {
      final unidadeSelecionada = controller.unidadeSelecionada.value;
      final visualizacao = controller.somenteVisualizacao.value;
      final criando = unidadeSelecionada == null;

      final titulo = criando
          ? 'Nova Unidade'
          : visualizacao
          ? 'Detalhes da Unidade'
          : 'Editar Unidade';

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
                        criando: criando,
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
        ? 'Cadastre uma nova unidade para utilização no sistema.'
        : visualizacao
        ? 'Consulte as informações cadastradas da unidade.'
        : 'Altere as informações da unidade selecionada.';

    return Row(
      children: [
        IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
          color: UnidadeFormPage.corTextoPrincipal,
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
                  color: UnidadeFormPage.corTextoPrincipal,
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
  final UnidadesController controller;
  final bool criando;
  final bool visualizacao;

  const _FormCard({
    required this.controller,
    required this.criando,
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
                    SizedBox(
                      width: 220,
                      child: _CustomTextField(
                        controller: controller.unidadeIdController,
                        enabled: criando && !visualizacao,
                        label: 'ID da Unidade',
                        hint: 'Ex: 101',
                        icon: Icons.numbers_rounded,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: _CustomTextField(
                        controller: controller.descricaoController,
                        enabled: !visualizacao,
                        label: 'Descrição / Nome',
                        hint: 'Ex: Unidade Matriz',
                        icon: Icons.business_rounded,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _CustomTextField(
                    controller: controller.unidadeIdController,
                    enabled: criando && !visualizacao,
                    label: 'ID da Unidade',
                    hint: 'Ex: 101',
                    icon: Icons.numbers_rounded,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 20),
                  _CustomTextField(
                    controller: controller.descricaoController,
                    enabled: !visualizacao,
                    label: 'Descrição / Nome',
                    hint: 'Ex: Unidade Matriz',
                    icon: Icons.business_rounded,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          _StatusSwitch(
            controller: controller,
            visualizacao: visualizacao,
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
            color: UnidadeFormPage.verdePoty.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.business_rounded,
            color: UnidadeFormPage.verdePoty,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informações da Unidade',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: UnidadeFormPage.corTextoPrincipal,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Preencha os dados básicos e o status da unidade.',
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

class _StatusSwitch extends StatelessWidget {
  final UnidadesController controller;
  final bool visualizacao;

  const _StatusSwitch({
    required this.controller,
    required this.visualizacao,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: SwitchListTile(
          value: controller.unidadeAtiva.value,
          onChanged: visualizacao
              ? null
              : (value) {
            controller.unidadeAtiva.value = value;
          },
          title: const Text(
            'Unidade Ativa',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: UnidadeFormPage.corTextoPrincipal,
            ),
          ),
          subtitle: Text(
            controller.unidadeAtiva.value
                ? 'Esta unidade está disponível para uso.'
                : 'Esta unidade está inativa no sistema.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          activeColor: UnidadeFormPage.verdePoty,
          secondary: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: controller.unidadeAtiva.value
                  ? UnidadeFormPage.verdePoty.withOpacity(0.1)
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              controller.unidadeAtiva.value
                  ? Icons.check_circle_rounded
                  : Icons.cancel_rounded,
              color: controller.unidadeAtiva.value
                  ? UnidadeFormPage.verdePoty
                  : Colors.grey.shade400,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _SalvarButton extends StatelessWidget {
  final UnidadesController controller;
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
                color: UnidadeFormPage.verdePoty.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: ElevatedButton(
          onPressed: controller.salvando.value ? null : controller.salvar,
          style: ElevatedButton.styleFrom(
            backgroundColor: UnidadeFormPage.verdePoty,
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
                    ? Icons.add_business_rounded
                    : Icons.save_rounded,
              ),
              const SizedBox(width: 12),
              Text(
                criando ? 'Criar Unidade' : 'Salvar Alterações',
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
              'Você está visualizando este registro. Apenas administradores podem realizar edições.',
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
            color: UnidadeFormPage.corTextoPrincipal,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w600,
            ),
            prefixIcon: Icon(
              icon,
              color: UnidadeFormPage.verdePoty,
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
                color: UnidadeFormPage.verdePoty.withOpacity(0.14),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: UnidadeFormPage.verdePoty,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}