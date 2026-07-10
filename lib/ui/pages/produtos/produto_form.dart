import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:potyretiradasapp/ui/pages/produtos/produtos_controller.dart';

class ProdutoFormPage extends StatelessWidget {
  const ProdutoFormPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProdutosController>();

    return Obx(() {
      final produtoSelecionado = controller.produtoSelecionado.value;
      final visualizacao = controller.somenteVisualizacao.value;
      final criando = produtoSelecionado == null;

      final titulo = criando
          ? 'Novo Produto'
          : visualizacao
          ? 'Detalhes do Produto'
          : 'Editar Produto';

      return LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 1000;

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
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isDesktop) ...[
                        _DesktopFormTopBar(
                          title: titulo,
                          criando: criando,
                          visualizacao: visualizacao,
                        ),
                        const SizedBox(height: 28),
                      ],

                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 360,
                              child: _ImagemProduto(controller: controller),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                children: [
                                  _ProdutoFormCard(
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
                                  if (visualizacao)
                                    const _VisualizacaoAviso(),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _ImagemProduto(controller: controller),
                        const SizedBox(height: 20),
                        _ProdutoFormCard(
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
                      ],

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
  final bool criando;
  final bool visualizacao;

  const _DesktopFormTopBar({
    required this.title,
    required this.criando,
    required this.visualizacao,
  });

  @override
  Widget build(BuildContext context) {
    final subtitulo = criando
        ? 'Cadastre um novo produto com imagem, código e código de barras.'
        : visualizacao
        ? 'Consulte as informações cadastradas do produto.'
        : 'Altere as informações do produto selecionado.';

    return Row(
      children: [
        IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
          color: ProdutoFormPage.corTextoPrincipal,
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
                  color: ProdutoFormPage.corTextoPrincipal,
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

class _ProdutoFormCard extends StatelessWidget {
  final ProdutosController controller;
  final bool criando;
  final bool visualizacao;

  const _ProdutoFormCard({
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
              final isWide = constraints.maxWidth >= 700;

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 230,
                      child: _CustomTextField(
                        controller: controller.produtoIdController,
                        enabled: criando && !visualizacao,
                        label: 'Código do Produto',
                        hint: 'Ex: COCA350',
                        icon: Icons.tag_rounded,
                        textCapitalization: TextCapitalization.characters,
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: _CustomTextField(
                        controller: controller.descricaoController,
                        enabled: !visualizacao,
                        label: 'Descrição',
                        hint: 'Ex: Roller Cola 2L',
                        icon: Icons.description_rounded,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _CustomTextField(
                    controller: controller.produtoIdController,
                    enabled: criando && !visualizacao,
                    label: 'Código do Produto',
                    hint: 'Ex: COCA350',
                    icon: Icons.tag_rounded,
                    textCapitalization: TextCapitalization.characters,
                  ),
                  const SizedBox(height: 18),
                  _CustomTextField(
                    controller: controller.descricaoController,
                    enabled: !visualizacao,
                    label: 'Descrição',
                    hint: 'Ex: Roller Cola 2L',
                    icon: Icons.description_rounded,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 18),

          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 500;

              if (!isWide) {
                return Column(
                  children: [
                    _CustomTextField(
                      controller: controller.codigoBarrasController,
                      enabled: !visualizacao,
                      label: 'Código de Barras',
                      hint: 'EAN-13 / QR Code',
                      icon: Icons.qr_code_2_rounded,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    _LeitorCodigoButton(
                      enabled: !visualizacao,
                      onPressed: controller.abrirLeitorCodigoBarras,
                      fullWidth: true,
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _CustomTextField(
                      controller: controller.codigoBarrasController,
                      enabled: !visualizacao,
                      label: 'Código de Barras',
                      hint: 'EAN-13 / QR Code',
                      icon: Icons.qr_code_2_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _LeitorCodigoButton(
                    enabled: !visualizacao,
                    onPressed: controller.abrirLeitorCodigoBarras,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          Obx(
                () => _StatusCard(
              value: controller.produtoAtivo.value,
              enabled: !visualizacao,
              onChanged: (value) {
                controller.produtoAtivo.value = value;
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
            color: ProdutoFormPage.verdePoty.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.inventory_2_rounded,
            color: ProdutoFormPage.verdePoty,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informações do Produto',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: ProdutoFormPage.corTextoPrincipal,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Cadastre código, descrição, barras, imagem e status.',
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
  final ProdutosController controller;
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
                color: ProdutoFormPage.verdePoty.withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: ElevatedButton(
          onPressed: controller.salvando.value ? null : controller.salvar,
          style: ElevatedButton.styleFrom(
            backgroundColor: ProdutoFormPage.verdePoty,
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
                criando ? Icons.add_box_rounded : Icons.save_rounded,
              ),
              const SizedBox(width: 12),
              Text(
                criando ? 'Criar Produto' : 'Salvar Alterações',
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

class _ImagemProduto extends StatelessWidget {
  final ProdutosController controller;

  const _ImagemProduto({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final produto = controller.produtoSelecionado.value;
      final imagemBytes = controller.imagemBytes.value;
      final imagemUrl = produto?.imagem;
      final visualizacao = controller.somenteVisualizacao.value;

      final temImagemBytes = imagemBytes != null;
      final temImagemUrl = imagemUrl != null && imagemUrl.isNotEmpty;
      final temImagem = temImagemBytes || temImagemUrl;

      Widget imagemWidget;

      if (temImagemBytes) {
        imagemWidget = Image.memory(
          imagemBytes,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        );
      } else if (temImagemUrl) {
        imagemWidget = Image.network(
          imagemUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, __, ___) => const _SemImagemPlaceholder(),
        );
      } else {
        imagemWidget = const _SemImagemPlaceholder();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Imagem do Produto',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: temImagem
                ? () {
              _abrirImagem(context, imagemBytes, imagemUrl);
            }
                : null,
            child: Container(
              height: 230,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.black.withOpacity(0.05)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: imagemWidget),

                  if (temImagem)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.open_in_full_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Abrir imagem',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (!visualizacao)
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: FloatingActionButton.small(
                        heroTag: 'btn_img',
                        onPressed: controller.selecionarImagem,
                        backgroundColor: Colors.white,
                        foregroundColor: ProdutoFormPage.verdePoty,
                        elevation: 4,
                        child: const Icon(Icons.add_a_photo_rounded),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  void _abrirImagem(
      BuildContext context,
      dynamic imagemBytes,
      String? imagemUrl,
      ) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.92),
      builder: (_) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4,
                    child: Center(
                      child: imagemBytes != null
                          ? Image.memory(
                        imagemBytes,
                        fit: BoxFit.contain,
                      )
                          : Image.network(
                        imagemUrl ?? '',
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

class _SemImagemPlaceholder extends StatelessWidget {
  const _SemImagemPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF3F4F6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_rounded,
            size: 52,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 8),
          Text(
            'Nenhuma imagem',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Toque no botão para adicionar uma foto.',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeitorCodigoButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onPressed;
  final bool fullWidth;

  const _LeitorCodigoButton({
    required this.enabled,
    required this.onPressed,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = Container(
      height: 56,
      width: fullWidth ? double.infinity : 56,
      decoration: BoxDecoration(
        color: enabled ? ProdutoFormPage.verdePoty : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          if (enabled)
            BoxShadow(
              color: ProdutoFormPage.verdePoty.withOpacity(0.24),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(18),
          child: Center(
            child: fullWidth
                ? const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.white,
                ),
                SizedBox(width: 10),
                Text(
                  'Ler Código de Barras',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            )
                : const Icon(
              Icons.qr_code_scanner_rounded,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );

    return button;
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
              ? ProdutoFormPage.verdePoty.withOpacity(0.16)
              : Colors.grey.shade200,
        ),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: enabled ? onChanged : null,
        title: const Text(
          'Produto Ativo',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: ProdutoFormPage.corTextoPrincipal,
          ),
        ),
        subtitle: Text(
          value ? 'Este produto está ativo.' : 'Este produto está inativo.',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade500,
          ),
        ),
        activeColor: ProdutoFormPage.verdePoty,
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: value
                ? ProdutoFormPage.verdePoty.withOpacity(0.1)
                : Colors.grey.shade200,
            shape: BoxShape.circle,
          ),
          child: Icon(
            value ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: value ? ProdutoFormPage.verdePoty : Colors.grey.shade400,
            size: 20,
          ),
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
            color: ProdutoFormPage.corTextoPrincipal,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: ProdutoFormPage.verdePoty,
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
                color: ProdutoFormPage.verdePoty.withOpacity(0.14),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: ProdutoFormPage.verdePoty,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}