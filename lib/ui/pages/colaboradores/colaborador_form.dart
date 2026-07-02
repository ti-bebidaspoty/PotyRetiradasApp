import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:potyretiradasapp/data/models/tipo_model.dart';
import 'package:potyretiradasapp/ui/pages/colaboradores/colaboradores_controller.dart';

class ColaboradorFormPage extends StatelessWidget {
  const ColaboradorFormPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ColaboradoresController>();

    return Obx(() {
      final colaboradorSelecionado = controller.colaboradorSelecionado.value;
      final visualizacao = controller.somenteVisualizacao.value;
      final criando = colaboradorSelecionado == null;

      final unidadeTexto = _obterTextoUnidade(controller);
      final tipoTexto = _obterTextoTipo(controller);

      return Scaffold(
        backgroundColor: corFundo,
        appBar: AppBar(
          title: Text(
            criando
                ? 'Novo Colaborador'
                : visualizacao
                ? 'Detalhes'
                : 'Editar Colaborador',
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
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          physics: const BouncingScrollPhysics(),
          children: [
            Container(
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
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: verdePoty.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.badge_rounded,
                          color: verdePoty,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Informações do Colaborador',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: corTextoPrincipal,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Cadastre os dados e o tipo do colaborador.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  _CustomTextField(
                    controller: controller.codigoAlternativoController,
                    enabled: !visualizacao,
                    label: 'Código Alternativo',
                    hint: 'Ex: 1234',
                    icon: Icons.numbers_rounded,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 18),

                  _CustomTextField(
                    controller: controller.nomeController,
                    enabled: !visualizacao,
                    label: 'Nome Completo',
                    hint: 'Digite o nome do colaborador',
                    icon: Icons.person_rounded,
                    textCapitalization: TextCapitalization.words,
                  ),

                  const SizedBox(height: 18),

                  _ActionField(
                    label: 'Unidade',
                    value: unidadeTexto,
                    placeholder: 'Unidade não identificada',
                    icon: Icons.business_rounded,
                    suffixIcon: Icons.lock_rounded,
                    enabled: false,
                    helperText: 'A unidade é definida automaticamente pelo login.',
                    onTap: null,
                  ),

                  const SizedBox(height: 18),

                  _ActionField(
                    label: 'Tipo de Colaborador',
                    value: tipoTexto,
                    placeholder: 'Selecionar tipo',
                    icon: Icons.category_rounded,
                    suffixIcon: Icons.search_rounded,
                    enabled: !visualizacao,
                    onTap: () => _abrirSeletorTipo(context, controller),
                  ),

                  const SizedBox(height: 24),

                  _StatusCard(
                    value: controller.colaboradorAtivo.value,
                    enabled: !visualizacao,
                    onChanged: (value) {
                      controller.colaboradorAtivo.value = value;
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            if (!visualizacao)
              Obx(
                    () => Container(
                  height: 60,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      if (!controller.salvando.value)
                        BoxShadow(
                          color: verdePoty.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: controller.salvando.value
                        ? null
                        : controller.salvar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: verdePoty,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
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
                          criando
                              ? 'Criar Colaborador'
                              : 'Salvar Alterações',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            if (visualizacao)
              Container(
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
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 40),
          ],
        ),
      );
    });
  }

  String _obterTextoUnidade(ColaboradoresController controller) {
    final unidadeId = controller.unidadeIdSelecionada.value;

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

  String _obterTextoTipo(ColaboradoresController controller) {
    final tipoId = controller.tipoIdSelecionado.value;

    if (tipoId == null || tipoId.isEmpty) {
      return '';
    }

    final tipos = controller.tipos.where(
          (tipo) => tipo.tipoId == tipoId,
    );

    if (tipos.isEmpty) {
      return tipoId;
    }

    final tipo = tipos.first;
    return '${tipo.tipoId} - ${tipo.descricao}';
  }

  Future<void> _abrirSeletorTipo(
      BuildContext context,
      ColaboradoresController controller,
      ) async {
    final tipoSelecionado = await showModalBottomSheet<TipoModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _TipoPickerBottomSheet(
          tipos: controller.tipos.toList(),
          tipoIdSelecionado: controller.tipoIdSelecionado.value,
        );
      },
    );

    if (tipoSelecionado == null) {
      return;
    }

    controller.tipoIdSelecionado.value = tipoSelecionado.tipoId;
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
            color: ColaboradorFormPage.corTextoPrincipal,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: ColaboradorFormPage.verdePoty,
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
                color: ColaboradorFormPage.verdePoty.withOpacity(0.14),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: ColaboradorFormPage.verdePoty,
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
                      ? ColaboradorFormPage.verdePoty.withOpacity(0.14)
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
                          ? ColaboradorFormPage.verdePoty.withOpacity(0.10)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      size: 21,
                      color: enabled
                          ? ColaboradorFormPage.verdePoty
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
                            ? ColaboradorFormPage.corTextoPrincipal
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    suffixIcon,
                    size: 22,
                    color: enabled
                        ? ColaboradorFormPage.verdePoty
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

class _StatusCard extends StatelessWidget {
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _StatusCard({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: value
              ? ColaboradorFormPage.verdePoty.withOpacity(0.16)
              : Colors.grey.shade200,
        ),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: enabled ? onChanged : null,
        title: const Text(
          'Colaborador Ativo',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: ColaboradorFormPage.corTextoPrincipal,
          ),
        ),
        subtitle: Text(
          value ? 'Este colaborador está ativo.' : 'Este colaborador está inativo.',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade500,
          ),
        ),
        activeColor: ColaboradorFormPage.verdePoty,
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: value
                ? ColaboradorFormPage.verdePoty.withOpacity(0.1)
                : Colors.grey.shade200,
            shape: BoxShape.circle,
          ),
          child: Icon(
            value ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: value
                ? ColaboradorFormPage.verdePoty
                : Colors.grey.shade400,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _TipoPickerBottomSheet extends StatefulWidget {
  final List<TipoModel> tipos;
  final String? tipoIdSelecionado;

  const _TipoPickerBottomSheet({
    required this.tipos,
    required this.tipoIdSelecionado,
  });

  @override
  State<_TipoPickerBottomSheet> createState() => _TipoPickerBottomSheetState();
}

class _TipoPickerBottomSheetState extends State<_TipoPickerBottomSheet> {
  final pesquisaController = TextEditingController();
  String termo = '';

  @override
  void dispose() {
    pesquisaController.dispose();
    super.dispose();
  }

  List<TipoModel> get tiposFiltrados {
    final pesquisa = termo.trim().toLowerCase();

    if (pesquisa.isEmpty) {
      return widget.tipos;
    }

    return widget.tipos.where((tipo) {
      return tipo.tipoId.toLowerCase().contains(pesquisa) ||
          tipo.descricao.toLowerCase().contains(pesquisa);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tipos = tiposFiltrados;

    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          margin: const EdgeInsets.all(12),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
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
                      color: ColaboradorFormPage.verdePoty.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.category_rounded,
                      color: ColaboradorFormPage.verdePoty,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Selecionar Tipo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: ColaboradorFormPage.corTextoPrincipal,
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
                  color: ColaboradorFormPage.corTextoPrincipal,
                ),
                decoration: InputDecoration(
                  hintText: 'Pesquisar tipo...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: ColaboradorFormPage.verdePoty,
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
                      color: ColaboradorFormPage.verdePoty,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: tipos.isEmpty
                    ? Center(
                  child: Text(
                    'Nenhum tipo encontrado.',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
                    : ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: tipos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final tipo = tipos[index];
                    final selecionado =
                        tipo.tipoId == widget.tipoIdSelecionado;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pop(tipo);
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Ink(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: selecionado
                                ? ColaboradorFormPage.verdePoty
                                .withOpacity(0.10)
                                : const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selecionado
                                  ? ColaboradorFormPage.verdePoty
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: selecionado
                                      ? ColaboradorFormPage.verdePoty
                                      : ColaboradorFormPage.verdePoty
                                      .withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Icons.badge_rounded,
                                  color: selecionado
                                      ? Colors.white
                                      : ColaboradorFormPage.verdePoty,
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
                                      tipo.descricao,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        color: ColaboradorFormPage
                                            .corTextoPrincipal,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      tipo.tipoId,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (selecionado)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: ColaboradorFormPage.verdePoty,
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
    );
  }
}