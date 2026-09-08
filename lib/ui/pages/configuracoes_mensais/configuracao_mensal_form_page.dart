import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:potyretiradasapp/data/models/produto_model.dart';
import 'package:potyretiradasapp/ui/pages/configuracoes_mensais/configuracoes_mensais_controller.dart';

class ConfiguracaoMensalFormPage extends StatelessWidget {
  const ConfiguracaoMensalFormPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ConfiguracoesMensaisController>();

    return Obx(() {
      final configuracaoSelecionada = controller.configuracaoSelecionada.value;
      final visualizacao = controller.somenteVisualizacao.value;
      final criando = configuracaoSelecionada == null;

      final titulo = criando
          ? 'Nova Configuração'
          : visualizacao
          ? 'Detalhes da Configuração'
          : 'Editar Configuração';

      final unidadeTexto = _obterTextoUnidade(controller);
      final produtoTexto = _obterTextoProduto(controller);
      final anoMesTexto = _formatarAnoMesTela(controller.anoMesController.text);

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
              scrolledUnderElevation: 0,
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
                  constraints: const BoxConstraints(maxWidth: 980),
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
                        anoMesTexto: anoMesTexto,
                        unidadeTexto: unidadeTexto,
                        produtoTexto: produtoTexto,
                        onSelecionarAnoMes: () =>
                            _abrirSeletorAnoMes(context, controller),
                        onSelecionarProduto: () =>
                            _abrirSeletorProduto(context, controller),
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

  String _obterTextoUnidade(ConfiguracoesMensaisController controller) {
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

  String _obterTextoProduto(ConfiguracoesMensaisController controller) {
    final produtoId = controller.produtoIdSelecionado.value;

    if (produtoId == null || produtoId.isEmpty) {
      return '';
    }

    final produtos = controller.produtos.where(
          (produto) => produto.produtoId == produtoId,
    );

    if (produtos.isEmpty) {
      return produtoId;
    }

    final produto = produtos.first;
    return '${produto.produtoId} - ${produto.descricao}';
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

  Future<void> _abrirSeletorAnoMes(
      BuildContext context,
      ConfiguracoesMensaisController controller,
      ) async {
    final inicial = _obterAnoMesInicial(controller.anoMesController.text);

    final selecionado = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _AnoMesPickerBottomSheet(
          dataInicial: inicial,
        );
      },
    );

    if (selecionado == null) {
      return;
    }

    final mes = selecionado.month.toString().padLeft(2, '0');
    controller.anoMesController.text = '${selecionado.year}$mes';

    final produtoIdAtual = controller.produtoIdSelecionado.value;
    if (produtoIdAtual != null) {
      final disponiveis = controller
          .produtosDisponiveisParaAnoMes(controller.anoMesController.text)
          .map((produto) => produto.produtoId);

      if (!disponiveis.contains(produtoIdAtual)) {
        controller.produtoIdSelecionado.value = null;
      }
    }
  }

  Future<void> _abrirSeletorProduto(
      BuildContext context,
      ConfiguracoesMensaisController controller,
      ) async {
    final produtoSelecionado = await showModalBottomSheet<ProdutoModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _ProdutoPickerBottomSheet(
          produtos: controller
              .produtosDisponiveisParaAnoMes(controller.anoMesController.text),
          produtoIdSelecionado: controller.produtoIdSelecionado.value,
        );
      },
    );

    if (produtoSelecionado == null) {
      return;
    }

    controller.produtoIdSelecionado.value = produtoSelecionado.produtoId;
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
        ? 'Cadastre uma nova configuração mensal de retirada por produto.'
        : visualizacao
        ? 'Consulte as informações cadastradas da configuração mensal.'
        : 'Altere as informações da configuração mensal selecionada.';

    return Row(
      children: [
        IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
          color: ConfiguracaoMensalFormPage.corTextoPrincipal,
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
                  color: ConfiguracaoMensalFormPage.corTextoPrincipal,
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
  final ConfiguracoesMensaisController controller;
  final bool visualizacao;
  final String anoMesTexto;
  final String unidadeTexto;
  final String produtoTexto;
  final VoidCallback onSelecionarAnoMes;
  final VoidCallback onSelecionarProduto;

  const _FormCard({
    required this.controller,
    required this.visualizacao,
    required this.anoMesTexto,
    required this.unidadeTexto,
    required this.produtoTexto,
    required this.onSelecionarAnoMes,
    required this.onSelecionarProduto,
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
              final isWide = constraints.maxWidth >= 760;

              final anoMesField = _ActionField(
                label: 'Ano / Mês',
                value: anoMesTexto,
                placeholder: 'Selecionar mês',
                icon: Icons.calendar_month_rounded,
                suffixIcon: Icons.event_rounded,
                enabled: !visualizacao,
                onTap: onSelecionarAnoMes,
              );

              final unidadeField = _ActionField(
                label: 'Unidade',
                value: unidadeTexto,
                placeholder: 'Unidade não identificada',
                icon: Icons.business_rounded,
                suffixIcon: Icons.lock_rounded,
                enabled: false,
                helperText: 'A unidade é definida automaticamente pelo login.',
                onTap: null,
              );

              final produtoField = _ActionField(
                label: 'Produto',
                value: produtoTexto,
                placeholder: 'Selecionar produto',
                icon: Icons.local_drink_rounded,
                suffixIcon: Icons.search_rounded,
                enabled: !visualizacao,
                onTap: onSelecionarProduto,
              );

              final minimoField = _QuantidadeField(
                controller: controller.minimoController,
                enabled: !visualizacao,
                label: 'Mínimo',
                icon: Icons.remove_circle_outline_rounded,
                onDiminuir: controller.decrementarMinimo,
                onAdicionar: controller.incrementarMinimo,
              );

              final maximoField = _QuantidadeField(
                controller: controller.maximoController,
                enabled: !visualizacao,
                label: 'Máximo',
                icon: Icons.add_circle_outline_rounded,
                onDiminuir: controller.decrementarMaximo,
                onAdicionar: controller.incrementarMaximo,
              );

              if (isWide) {
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: anoMesField),
                        const SizedBox(width: 18),
                        Expanded(child: unidadeField),
                      ],
                    ),
                    const SizedBox(height: 18),
                    produtoField,
                    const SizedBox(height: 26),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: minimoField),
                        const SizedBox(width: 18),
                        Expanded(child: maximoField),
                      ],
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  anoMesField,
                  const SizedBox(height: 18),
                  unidadeField,
                  const SizedBox(height: 18),
                  produtoField,
                  const SizedBox(height: 26),
                  if (constraints.maxWidth >= 520)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: minimoField),
                        const SizedBox(width: 16),
                        Expanded(child: maximoField),
                      ],
                    )
                  else ...[
                    minimoField,
                    const SizedBox(height: 18),
                    maximoField,
                  ],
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
            color: ConfiguracaoMensalFormPage.verdePoty.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.tune_rounded,
            color: ConfiguracaoMensalFormPage.verdePoty,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Parâmetros Mensais',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: ConfiguracaoMensalFormPage.corTextoPrincipal,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Defina o mês, produto e limites de retirada.',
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
  final ConfiguracoesMensaisController controller;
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
                color: ConfiguracaoMensalFormPage.verdePoty.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: ElevatedButton(
          onPressed: controller.salvando.value ? null : controller.salvar,
          style: ElevatedButton.styleFrom(
            backgroundColor: ConfiguracaoMensalFormPage.verdePoty,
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
                criando ? 'Criar Configuração' : 'Salvar Alterações',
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
              'Você está visualizando este registro. Apenas administradores podem criar ou editar configurações.',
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
                      ? ConfiguracaoMensalFormPage.verdePoty.withOpacity(0.14)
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
                          ? ConfiguracaoMensalFormPage.verdePoty.withOpacity(0.10)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      size: 21,
                      color: enabled
                          ? ConfiguracaoMensalFormPage.verdePoty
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
                            ? ConfiguracaoMensalFormPage.corTextoPrincipal
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    suffixIcon,
                    size: 22,
                    color: enabled
                        ? ConfiguracaoMensalFormPage.verdePoty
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

class _QuantidadeField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool enabled;
  final VoidCallback onDiminuir;
  final VoidCallback onAdicionar;

  const _QuantidadeField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.onDiminuir,
    required this.onAdicionar,
    this.enabled = true,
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
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: ConfiguracaoMensalFormPage.corTextoPrincipal,
          ),
          decoration: InputDecoration(
            prefixIcon: IconButton(
              onPressed: enabled ? onDiminuir : null,
              icon: const Icon(Icons.remove_rounded),
              color: ConfiguracaoMensalFormPage.verdePoty,
            ),
            suffixIcon: IconButton(
              onPressed: enabled ? onAdicionar : null,
              icon: const Icon(Icons.add_rounded),
              color: ConfiguracaoMensalFormPage.verdePoty,
            ),
            hintText: '0',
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
                color: ConfiguracaoMensalFormPage.verdePoty.withOpacity(0.14),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: ConfiguracaoMensalFormPage.verdePoty,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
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
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: ConfiguracaoMensalFormPage.verdePoty.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.calendar_month_rounded,
                    color: ConfiguracaoMensalFormPage.verdePoty,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Selecionar Ano / Mês',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: ConfiguracaoMensalFormPage.corTextoPrincipal,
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
                    onPressed: () {
                      setState(() {
                        anoSelecionado--;
                      });
                    },
                    icon: const Icon(Icons.chevron_left_rounded),
                    color: ConfiguracaoMensalFormPage.verdePoty,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        anoSelecionado.toString(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: ConfiguracaoMensalFormPage.corTextoPrincipal,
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
                    color: ConfiguracaoMensalFormPage.verdePoty,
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
                          ? ConfiguracaoMensalFormPage.verdePoty
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selecionado
                            ? ConfiguracaoMensalFormPage.verdePoty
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
                              : ConfiguracaoMensalFormPage.corTextoPrincipal,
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
                      backgroundColor: ConfiguracaoMensalFormPage.verdePoty,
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

class _ProdutoPickerBottomSheet extends StatefulWidget {
  final List<ProdutoModel> produtos;
  final String? produtoIdSelecionado;

  const _ProdutoPickerBottomSheet({
    required this.produtos,
    required this.produtoIdSelecionado,
  });

  @override
  State<_ProdutoPickerBottomSheet> createState() =>
      _ProdutoPickerBottomSheetState();
}

class _ProdutoPickerBottomSheetState extends State<_ProdutoPickerBottomSheet> {
  final pesquisaController = TextEditingController();
  String termo = '';

  @override
  void dispose() {
    pesquisaController.dispose();
    super.dispose();
  }

  List<ProdutoModel> get produtosFiltrados {
    final pesquisa = termo.trim().toLowerCase();

    if (pesquisa.isEmpty) {
      return widget.produtos;
    }

    return widget.produtos.where((produto) {
      return produto.produtoId.toLowerCase().contains(pesquisa) ||
          produto.descricao.toLowerCase().contains(pesquisa);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final produtos = produtosFiltrados;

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
                      color:
                      ConfiguracaoMensalFormPage.verdePoty.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.local_drink_rounded,
                      color: ConfiguracaoMensalFormPage.verdePoty,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Selecionar Produto',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: ConfiguracaoMensalFormPage.corTextoPrincipal,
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
                  color: ConfiguracaoMensalFormPage.corTextoPrincipal,
                ),
                decoration: InputDecoration(
                  hintText: 'Pesquisar por código ou descrição...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: ConfiguracaoMensalFormPage.verdePoty,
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
                      color: ConfiguracaoMensalFormPage.verdePoty,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: produtos.isEmpty
                    ? Center(
                  child: Text(
                    'Nenhum produto encontrado.',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
                    : ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: produtos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final produto = produtos[index];
                    final selecionado =
                        produto.produtoId == widget.produtoIdSelecionado;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pop(produto);
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Ink(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: selecionado
                                ? ConfiguracaoMensalFormPage.verdePoty
                                .withOpacity(0.10)
                                : const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selecionado
                                  ? ConfiguracaoMensalFormPage.verdePoty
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
                                      ? ConfiguracaoMensalFormPage
                                      .verdePoty
                                      : ConfiguracaoMensalFormPage.verdePoty
                                      .withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Icons.inventory_2_rounded,
                                  color: selecionado
                                      ? Colors.white
                                      : ConfiguracaoMensalFormPage
                                      .verdePoty,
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
                                      produto.descricao,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        color: ConfiguracaoMensalFormPage
                                            .corTextoPrincipal,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      produto.produtoId,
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
                                  color: ConfiguracaoMensalFormPage
                                      .verdePoty,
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