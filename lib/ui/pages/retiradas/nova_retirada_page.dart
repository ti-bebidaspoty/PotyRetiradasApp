import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:potyretiradasapp/data/models/produto_configurado_mes_model.dart';
import 'package:flutter/foundation.dart';
import 'package:potyretiradasapp/ui/pages/retiradas/nova_retirada_controller.dart';

class NovaRetiradaPage extends StatelessWidget {
  const NovaRetiradaPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NovaRetiradaController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: corFundo,
          appBar: AppBar(
            title: kIsWeb
                ? null
                : const Text(
              'Nova Retirada',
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
                    onPressed: controller.atualizarProdutosPorAnoMes,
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

            return _NovaRetiradaContent(
              controller: controller,
              isDesktop: isDesktop,
            );
          }),
        );
      },
    );
  }
}

class _NovaRetiradaContent extends StatelessWidget {
  final NovaRetiradaController controller;
  final bool isDesktop;

  const _NovaRetiradaContent({
    required this.controller,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: NovaRetiradaPage.verdePoty,
      onRefresh: controller.atualizarProdutosPorAnoMes,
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

                Obx(() {
                  final colaboradorSelecionado =
                      controller.colaboradorSelecionado.value != null;

                  if (isDesktop) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              _CabecalhoRetirada(controller: controller),
                              const SizedBox(height: 20),
                              _ColaboradorCard(controller: controller),
                              if (!colaboradorSelecionado) ...[
                                const SizedBox(height: 20),
                                const _SelecioneColaboradorAviso(),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: [
                              if (colaboradorSelecionado) ...[
                                _ProdutosCard(controller: controller),
                                const SizedBox(height: 20),
                                _ResumoCard(controller: controller),
                                const SizedBox(height: 24),
                                _BotaoRegistrar(controller: controller),
                              ] else
                                const _PainelAguardandoColaborador(),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      _CabecalhoRetirada(controller: controller),
                      const SizedBox(height: 20),
                      _ColaboradorCard(controller: controller),
                      if (!colaboradorSelecionado) ...[
                        const SizedBox(height: 20),
                        const _SelecioneColaboradorAviso(),
                      ],
                      if (colaboradorSelecionado) ...[
                        const SizedBox(height: 20),
                        _ProdutosCard(controller: controller),
                        const SizedBox(height: 20),
                        _ResumoCard(controller: controller),
                        const SizedBox(height: 32),
                        _BotaoRegistrar(controller: controller),
                      ],
                    ],
                  );
                }),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  final NovaRetiradaController controller;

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
                'Nova Retirada',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: NovaRetiradaPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Registre a retirada do colaborador com produtos configurados por mês e unidade.',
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
            onTap: controller.atualizarProdutosPorAnoMes,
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
                    color: NovaRetiradaPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: NovaRetiradaPage.verdePoty,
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

class _PainelAguardandoColaborador extends StatelessWidget {
  const _PainelAguardandoColaborador();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 420,
      padding: const EdgeInsets.all(32),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: NovaRetiradaPage.verdePoty.withOpacity(0.08),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.badge_rounded,
              color: NovaRetiradaPage.verdePoty,
              size: 42,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Selecione o colaborador',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: NovaRetiradaPage.corTextoPrincipal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Depois da seleção, os produtos configurados para o mês e unidade serão liberados para lançamento.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BotaoRegistrar extends StatelessWidget {
  final NovaRetiradaController controller;

  const _BotaoRegistrar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!controller.salvando.value)
              BoxShadow(
                color: NovaRetiradaPage.verdePoty.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: ElevatedButton(
          onPressed: controller.salvando.value ? null : controller.salvar,
          style: ElevatedButton.styleFrom(
            backgroundColor: NovaRetiradaPage.verdePoty,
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
              : const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_rounded),
              SizedBox(width: 12),
              Text(
                'Registrar Retirada',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CabecalhoRetirada extends StatelessWidget {
  final NovaRetiradaController controller;

  const _CabecalhoRetirada({required this.controller});

  @override
  Widget build(BuildContext context) {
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
          const _SectionHeader(
            icon: Icons.assignment_rounded,
            title: 'Informações Gerais',
            subtitle: 'Informe o período e a unidade da retirada.',
          ),
          const SizedBox(height: 28),

          _AnoMesField(controller: controller),

          const SizedBox(height: 18),

          Obx(() {
            final unidadeTexto = controller.unidadeId.value <= 0
                ? 'Não informada'
                : controller.unidadeDescricao.value.isNotEmpty
                ? controller.unidadeDescricao.value
                : 'Unidade ${controller.unidadeId.value}';

            return _ActionField(
              label: 'Unidade de Retirada',
              value: unidadeTexto,
              placeholder: 'Unidade não informada',
              icon: Icons.business_rounded,
              suffixIcon: Icons.lock_rounded,
              enabled: false,
              onTap: null,
              helperText: 'A unidade é definida automaticamente pelo login.',
            );
          }),
        ],
      ),
    );
  }
}

class _AnoMesField extends StatefulWidget {
  final NovaRetiradaController controller;

  const _AnoMesField({required this.controller});

  @override
  State<_AnoMesField> createState() => _AnoMesFieldState();
}

class _AnoMesFieldState extends State<_AnoMesField> {
  @override
  Widget build(BuildContext context) {
    final anoMesTexto = _formatarAnoMesTela(widget.controller.anoMesController.text);

    return _ActionField(
      label: 'Ano / Mês',
      value: anoMesTexto,
      placeholder: 'Selecionar mês',
      icon: Icons.calendar_month_rounded,
      suffixIcon: Icons.event_rounded,
      enabled: true,
      onTap: () => _abrirSeletorAnoMes(context),
    );
  }

  Future<void> _abrirSeletorAnoMes(BuildContext context) async {
    final inicial = _obterAnoMesInicial(widget.controller.anoMesController.text);

    final selecionado = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _AnoMesPickerBottomSheet(dataInicial: inicial);
      },
    );

    if (selecionado == null) {
      return;
    }

    final mes = selecionado.month.toString().padLeft(2, '0');

    setState(() {
      widget.controller.anoMesController.text = '${selecionado.year}$mes';
    });

    await widget.controller.atualizarProdutosPorAnoMes();
  }

  DateTime _obterAnoMesInicial(String anoMes) {
    final texto = anoMes.trim();

    if (texto.length == 6) {
      final ano = int.tryParse(texto.substring(0, 4));
      final mes = int.tryParse(texto.substring(4, 6));

      if (ano != null && mes != null && mes >= 1 && mes <= 12) {
        return DateTime(ano, mes, 1);
      }
    }

    final agora = DateTime.now();
    return DateTime(agora.year, agora.month, 1);
  }

  String _formatarAnoMesTela(String anoMes) {
    final texto = anoMes.trim();

    if (texto.length != 6) {
      return texto;
    }

    final ano = texto.substring(0, 4);
    final mes = texto.substring(4, 6);

    const meses = {
      '01': 'Janeiro',
      '02': 'Fevereiro',
      '03': 'Março',
      '04': 'Abril',
      '05': 'Maio',
      '06': 'Junho',
      '07': 'Julho',
      '08': 'Agosto',
      '09': 'Setembro',
      '10': 'Outubro',
      '11': 'Novembro',
      '12': 'Dezembro',
    };

    final mesNome = meses[mes];

    if (mesNome == null) {
      return texto;
    }

    return '$mesNome / $ano';
  }
}

class _AnoMesPickerBottomSheet extends StatefulWidget {
  final DateTime dataInicial;

  const _AnoMesPickerBottomSheet({
    required this.dataInicial,
  });

  @override
  State<_AnoMesPickerBottomSheet> createState() =>
      _AnoMesPickerBottomSheetState();
}

class _AnoMesPickerBottomSheetState extends State<_AnoMesPickerBottomSheet> {
  late int anoSelecionado;
  late int mesSelecionado;

  final meses = const [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];

  @override
  void initState() {
    super.initState();
    anoSelecionado = widget.dataInicial.year;
    mesSelecionado = widget.dataInicial.month;
  }

  @override
  Widget build(BuildContext context) {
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
            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 20),
            const _SectionHeader(
              icon: Icons.calendar_month_rounded,
              title: 'Selecionar Ano / Mês',
              subtitle: 'Escolha o mês da configuração da retirada.',
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        anoSelecionado--;
                      });
                    },
                    icon: const Icon(Icons.chevron_left_rounded),
                    color: NovaRetiradaPage.verdePoty,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        anoSelecionado.toString(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: NovaRetiradaPage.corTextoPrincipal,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        anoSelecionado++;
                      });
                    },
                    icon: const Icon(Icons.chevron_right_rounded),
                    color: NovaRetiradaPage.verdePoty,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: meses.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final mes = index + 1;
                final selecionado = mes == mesSelecionado;

                return InkWell(
                  onTap: () {
                    setState(() {
                      mesSelecionado = mes;
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: selecionado
                          ? NovaRetiradaPage.verdePoty
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selecionado
                            ? NovaRetiradaPage.verdePoty
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        meses[index],
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: selecionado
                              ? Colors.white
                              : NovaRetiradaPage.corTextoPrincipal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),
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
                    onPressed: () {
                      Navigator.of(context).pop(
                        DateTime(anoSelecionado, mesSelecionado, 1),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NovaRetiradaPage.verdePoty,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text(
                      'Confirmar',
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

class _CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData icon;
  final bool enabled;
  final TextInputType? keyboardType;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final Function(String)? onSubmitted;

  const _CustomTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.hint,
    this.enabled = true,
    this.keyboardType,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.onSubmitted,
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
          maxLength: maxLength,
          textCapitalization: textCapitalization,
          onSubmitted: onSubmitted,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: NovaRetiradaPage.corTextoPrincipal,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: NovaRetiradaPage.verdePoty,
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
                color: NovaRetiradaPage.verdePoty.withOpacity(0.14),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: NovaRetiradaPage.verdePoty,
                width: 1.4,
              ),
            ),
            counterText: '',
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
                      ? NovaRetiradaPage.verdePoty.withOpacity(0.14)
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
                          ? NovaRetiradaPage.verdePoty.withOpacity(0.10)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      size: 21,
                      color: enabled
                          ? NovaRetiradaPage.verdePoty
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
                            ? NovaRetiradaPage.corTextoPrincipal
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    suffixIcon,
                    size: 22,
                    color: enabled
                        ? NovaRetiradaPage.verdePoty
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

class _ColaboradorCard extends StatelessWidget {
  final NovaRetiradaController controller;

  const _ColaboradorCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final colaborador = controller.colaboradorSelecionado.value;
      final isSelected = colaborador != null;

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? NovaRetiradaPage.verdePoty.withOpacity(0.07)
                  : Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: isSelected
              ? Border.all(
            color: NovaRetiradaPage.verdePoty.withOpacity(0.22),
            width: 1.5,
          )
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: controller.abrirPesquisaColaborador,
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? NovaRetiradaPage.verdePoty.withOpacity(0.1)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            Icons.badge_rounded,
                            color: isSelected
                                ? NovaRetiradaPage.verdePoty
                                : Colors.grey.shade400,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isSelected ? 'Colaborador' : 'Quem vai receber?',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isSelected
                                    ? colaborador.nome
                                    : 'Selecionar Colaborador',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: isSelected
                                      ? NovaRetiradaPage.corTextoPrincipal
                                      : Colors.grey.shade400,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Cód: ${colaborador.codigoAlternativo ?? '-'} • ${colaborador.tipoDescricao ?? 'Sem tipo'}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade500,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(
                          isSelected ? Icons.edit_rounded : Icons.search_rounded,
                          color: isSelected
                              ? NovaRetiradaPage.verdePoty
                              : Colors.grey.shade400,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (isSelected) ...[
                const SizedBox(height: 20),

                _CustomTextField(
                  controller: controller.retiradoPorController,
                  label: 'Retirado por (Opcional)',
                  hint: 'Nome de quem está retirando',
                  icon: Icons.person_rounded,
                  textCapitalization: TextCapitalization.words,
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}


class _SelecioneColaboradorAviso extends StatelessWidget {
  const _SelecioneColaboradorAviso();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.orange.shade100),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Colors.orange.shade700,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Selecione o colaborador para liberar o campo "Retirado por" e os itens da retirada.',
              style: TextStyle(
                color: Colors.orange.shade900,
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

class _ProdutosCard extends StatelessWidget {
  final NovaRetiradaController controller;

  const _ProdutosCard({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final usarGrid = constraints.maxWidth >= 1050;

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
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
              // Cabeçalho
              Row(
                children: [
                  const Expanded(
                    child: _SectionHeader(
                      icon: Icons.shopping_basket_rounded,
                      title: 'Itens para Retirada',
                      subtitle:
                      'Selecione os produtos e quantidades.',
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Botão de bipagem continua normalmente
                  Tooltip(
                    message: 'Bipar produto',
                    child: IconButton.filled(
                      onPressed: controller.abrirLeitorProduto,
                      icon: const Icon(
                        Icons.qr_code_scanner_rounded,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor:
                        NovaRetiradaPage.verdePoty,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),
              Obx(
                    () => TextField(
                  controller:
                  controller.pesquisaProdutoController,
                  onChanged: controller.pesquisarProdutos,
                  textInputAction: TextInputAction.search,
                  keyboardType: TextInputType.text,
                  autocorrect: false,
                  decoration: InputDecoration(
                    hintText: 'Pesquisar produto pelo nome...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: NovaRetiradaPage.verdePoty,
                    ),
                    suffixIcon:
                    controller.termoPesquisaProduto.value.isEmpty
                        ? null
                        : IconButton(
                      tooltip: 'Limpar pesquisa',
                      onPressed:
                      controller.limparPesquisaProduto,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                      ),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    contentPadding:
                    const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: NovaRetiradaPage.verdePoty
                            .withOpacity(0.12),
                      ),
                    ),
                    focusedBorder:
                    const OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(18),
                      ),
                      borderSide: BorderSide(
                        color: NovaRetiradaPage.verdePoty,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Lista de produtos filtrada
              Obx(() {
                final todosProdutos =
                    controller.produtosConfigurados;

                final produtos =
                    controller.produtosConfiguradosFiltrados;

                // Não existem produtos configurados
                if (todosProdutos.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius:
                      BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.orange.shade100,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: Colors.orange.shade700,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Nenhum produto configurado para este período.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.orange.shade900,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Existem produtos, mas nenhum corresponde à pesquisa
                if (produtos.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius:
                      BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 38,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Nenhum produto encontrado',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            color: NovaRetiradaPage
                                .corTextoPrincipal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tente pesquisar por outro nome.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Desktop / Web
                //
                // Usamos Wrap em vez de GridView com altura fixa.
                // Assim o card cresce conforme o tamanho do nome.
                if (usarGrid) {
                  return LayoutBuilder(
                    builder: (context, gridConstraints) {
                      final larguraItem =
                          (gridConstraints.maxWidth - 12) / 2;

                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final produto in produtos)
                            SizedBox(
                              width: larguraItem,
                              child: _ProdutoRetiradaItem(
                                controller: controller,
                                produto: produto,
                              ),
                            ),
                        ],
                      );
                    },
                  );
                }

                // App / Mobile
                return ListView.separated(
                  shrinkWrap: true,
                  physics:
                  const NeverScrollableScrollPhysics(),
                  itemCount: produtos.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _ProdutoRetiradaItem(
                      controller: controller,
                      produto: produtos[index],
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _ProdutoRetiradaItem extends StatelessWidget {
  final NovaRetiradaController controller;
  final ProdutoConfiguradoMesModel produto;

  const _ProdutoRetiradaItem({
    required this.controller,
    required this.produto,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final quantidade =
      controller.quantidadeProduto(produto.produtoId);

      final isSelected = quantidade > 0;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? NovaRetiradaPage.verdePoty.withOpacity(0.05)
              : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? NovaRetiradaPage.verdePoty.withOpacity(0.28)
                : Colors.grey.shade200,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Parte superior:
            // imagem + informações do produto
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ImagemProduto(
                  produto: produto,
                  isSelected: isSelected,
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      // Nome completo
                      Text(
                        produto.produtoDescricao,
                        softWrap: true,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          height: 1.25,
                          color: isSelected
                              ? NovaRetiradaPage.verdePoty
                              : NovaRetiradaPage
                              .corTextoPrincipal,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Código
                      Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.tag_rounded,
                            size: 15,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Cód: ${produto.produtoId}',
                              softWrap: true,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      // Limite
                      Row(
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 15,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Limite: ${produto.minimo}-${produto.maximo}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Divisor visual
            Container(
              height: 1,
              color: Colors.grey.shade200,
            ),

            const SizedBox(height: 12),

            // Parte inferior:
            // texto + contador
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Quantidade',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? NovaRetiradaPage.verdePoty
                          .withOpacity(0.20)
                          : Colors.grey.shade200,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CounterButton(
                        icon: Icons.remove_rounded,
                        onPressed: isSelected
                            ? () => controller
                            .decrementarProduto(produto)
                            : null,
                      ),

                      Container(
                        constraints: const BoxConstraints(
                          minWidth: 38,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          quantidade.toString(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: isSelected
                                ? NovaRetiradaPage.verdePoty
                                : NovaRetiradaPage
                                .corTextoPrincipal,
                          ),
                        ),
                      ),

                      _CounterButton(
                        icon: Icons.add_rounded,
                        onPressed: () => controller
                            .incrementarProduto(produto),
                        isPrimary: true,
                      ),
                    ],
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

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isPrimary;

  const _CounterButton({
    required this.icon,
    required this.onPressed,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: 20,
      visualDensity: VisualDensity.compact,
      color: isPrimary ? NovaRetiradaPage.verdePoty : Colors.grey.shade600,
      disabledColor: Colors.grey.shade300,
    );
  }
}

class _ImagemProduto extends StatelessWidget {
  final ProdutoConfiguradoMesModel produto;
  final bool isSelected;

  const _ImagemProduto({
    required this.produto,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final imagem = produto.imagem;
    final temImagem = imagem != null && imagem.isNotEmpty;

    return GestureDetector(
      onTap: temImagem ? () => _abrirImagem(context, imagem) : null,
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? NovaRetiradaPage.verdePoty
                : Colors.grey.shade200,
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
                  errorBuilder: (_, __, ___) => _ProdutoPlaceholder(
                    isSelected: isSelected,
                  ),
                )
                    : _ProdutoPlaceholder(isSelected: isSelected),
              ),
              if (temImagem)
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.open_in_full_rounded,
                      color: Colors.white,
                      size: 10,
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
  final bool isSelected;

  const _ProdutoPlaceholder({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isSelected
          ? NovaRetiradaPage.verdePoty.withOpacity(0.08)
          : NovaRetiradaPage.verdePoty.withOpacity(0.05),
      child: const Icon(
        Icons.local_drink_rounded,
        color: NovaRetiradaPage.verdePoty,
        size: 28,
      ),
    );
  }
}

class _ResumoCard extends StatelessWidget {
  final NovaRetiradaController controller;

  const _ResumoCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.quantidadeTotal;
      final produtosSelecionados = controller.produtosSelecionados.length;

      if (total == 0) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              NovaRetiradaPage.verdePoty,
              NovaRetiradaPage.verdePoty.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: NovaRetiradaPage.verdePoty.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.shopping_basket_rounded,
              color: Colors.white,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$produtosSelecionados Itens Diferentes',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const Text(
                    'Total na Retirada',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                total.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                ),
              ),
            ),
          ],
        ),
      );
    });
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
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: NovaRetiradaPage.verdePoty.withOpacity(0.10),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            icon,
            color: NovaRetiradaPage.verdePoty,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: NovaRetiradaPage.corTextoPrincipal,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}