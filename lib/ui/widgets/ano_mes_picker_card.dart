import 'package:potyretiradasapp/core/utils/competencia.dart';
import 'package:flutter/material.dart';

/// Seletor compartilhado de competência para todas as telas.
Future<String?> selecionarCompetencia(BuildContext context, String valor) {
  final inicial = Competencia.valida(valor) ? valor.trim() : Competencia.atual();
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AnoMesPickerBottomSheet(dataInicial: inicial),
  );
}

const _verdePoty = Color(0xFF1B8F3A);
const _corTextoPrincipal = Color(0xFF1F2937);

/// Card com seletor de Ano/Mês reutilizável.
///
/// Exibe o campo de seleção de período e abre o seletor
/// de mês/ano ao ser tocado.
class AnoMesPickerCard extends StatefulWidget {
  const AnoMesPickerCard({
    super.key,
    required this.anoMesController,
    required this.onBuscar,
    this.habilitado = true,
  });

  /// Controller que armazena o valor no formato AAAAMM.
  final TextEditingController anoMesController;

  /// Callback chamado após o usuário confirmar um novo período.
  final Future<void> Function() onBuscar;
  final bool habilitado;

  @override
  State<AnoMesPickerCard> createState() => _AnoMesPickerCardState();
}

class _AnoMesPickerCardState extends State<AnoMesPickerCard> {
  @override
  Widget build(BuildContext context) {
    final anoMesTexto = Competencia.formatar(widget.anoMesController.text, porExtenso: true);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _AnoMesActionField(
              label: 'Competência',
              value: anoMesTexto,
              placeholder: 'Selecionar competência',
              icon: Icons.calendar_month_rounded,
              suffixIcon: Icons.event_rounded,
              onTap: widget.habilitado ? () => _abrirSeletorAnoMes(context) : null,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _abrirSeletorAnoMes(BuildContext context) async {
    final selecionado = await selecionarCompetencia(
      context, widget.anoMesController.text,
    );
    if (selecionado == null || !mounted || !widget.habilitado) return;
    setState(() => widget.anoMesController.text = selecionado);
    await widget.onBuscar();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widgets privados deste arquivo
// ─────────────────────────────────────────────────────────────────────────────

class _AnoMesActionField extends StatelessWidget {
  const _AnoMesActionField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.icon,
    required this.suffixIcon,
    required this.onTap,
  });

  final String label;
  final String value;
  final String placeholder;
  final IconData icon;
  final IconData suffixIcon;
  final VoidCallback? onTap;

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
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _verdePoty.withOpacity(0.14),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: _verdePoty.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, size: 21, color: _verdePoty),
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
                            ? _corTextoPrincipal
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(suffixIcon, size: 22, color: _verdePoty),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AnoMesPickerBottomSheet extends StatefulWidget {
  const _AnoMesPickerBottomSheet({required this.dataInicial});

  final String dataInicial;

  @override
  State<_AnoMesPickerBottomSheet> createState() =>
      _AnoMesPickerBottomSheetState();
}

class _AnoMesPickerBottomSheetState extends State<_AnoMesPickerBottomSheet> {
  late int anoSelecionado;
  late int mesSelecionado;

  static const _meses = Competencia.mesesAbreviados;

  @override
  void initState() {
    super.initState();
    anoSelecionado = int.parse(widget.dataInicial.substring(0, 4));
    mesSelecionado = int.parse(widget.dataInicial.substring(4));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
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
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _verdePoty.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          color: _verdePoty,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Selecionar competência',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: _corTextoPrincipal,
                          ),
                        ),
                      ),
                    ],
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
                          onPressed: anoSelecionado > Competencia.anoMinimo
                              ? () => setState(() => anoSelecionado--) : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                          color: _verdePoty,
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              anoSelecionado.toString(),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: _corTextoPrincipal,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: anoSelecionado < Competencia.anoMaximo
                              ? () => setState(() => anoSelecionado++) : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                          color: _verdePoty,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 12,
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
                        onTap: () => setState(() => mesSelecionado = mes),
                        borderRadius: BorderRadius.circular(16),
                        child: Ink(
                          decoration: BoxDecoration(
                            color: selecionado
                                ? _verdePoty
                                : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selecionado
                                  ? _verdePoty
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _meses[index],
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color:
                                selecionado ? Colors.white : _corTextoPrincipal,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: mesSelecionado == 13 ? _verdePoty : const Color(0xFFF3F4F6),
                        foregroundColor: mesSelecionado == 13 ? Colors.white : _verdePoty,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: mesSelecionado == 13 ? _verdePoty : Colors.grey.shade200),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => setState(() => mesSelecionado = 13),
                      child: const Text('13º Extra', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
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
                          onPressed: () => Navigator.of(context).pop(
                            Competencia.montar(anoSelecionado, mesSelecionado),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _verdePoty,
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
          ),
        ),
      ),
    );
  }
}
