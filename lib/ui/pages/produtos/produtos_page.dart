import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:potyretiradasapp/data/models/produto_model.dart';
import 'package:potyretiradasapp/ui/pages/produtos/produtos_controller.dart';

class ProdutosPage extends StatelessWidget {
  const ProdutosPage({super.key});

  static const verdePoty = Color(0xFF1B8F3A);
  static const verdeEscuro = Color(0xFF0F5F2A);
  static const corTextoPrincipal = Color(0xFF1F2937);
  static const corFundo = Color(0xFFF6F7F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProdutosController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        return Scaffold(
          backgroundColor: corFundo,
          appBar: AppBar(
            title: kIsWeb
                ? null
                : const Text(
              'Produtos',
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
              icon: const Icon(Icons.add),
              label: const Text(
                'Novo Produto',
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

            return _ProdutosContent(
              controller: controller,
              isDesktop: isDesktop,
            );
          }),
        );
      },
    );
  }
}

class _ProdutosContent extends StatelessWidget {
  final ProdutosController controller;
  final bool isDesktop;

  const _ProdutosContent({
    required this.controller,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: ProdutosPage.verdePoty,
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
              final produtos = controller.produtosFiltrados;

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
                              _ResumoProdutosCard(controller: controller),
                              const SizedBox(height: 20),
                              _PesquisaProdutosCard(controller: controller),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _ProdutosPainel(
                            produtos: produtos,
                            controller: controller,
                            isDesktop: true,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _ResumoProdutosCard(controller: controller),
                    const SizedBox(height: 20),
                    _PesquisaProdutosCard(controller: controller),
                    const SizedBox(height: 16),
                    _ProdutosPainel(
                      produtos: produtos,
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
  final ProdutosController controller;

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
                'Produtos',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: ProdutosPage.corTextoPrincipal,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Consulte, cadastre e gerencie os produtos disponíveis para retirada.',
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
                    color: ProdutosPage.verdePoty,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Atualizar',
                    style: TextStyle(
                      color: ProdutosPage.verdePoty,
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
            icon: const Icon(Icons.add_box_rounded),
            label: const Text('Novo Produto'),
            style: ElevatedButton.styleFrom(
              backgroundColor: ProdutosPage.verdePoty,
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

class _ResumoProdutosCard extends StatelessWidget {
  final ProdutosController controller;

  const _ResumoProdutosCard({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final total = controller.produtos.length;
      final ativos = controller.produtos.where((p) => p.status).length;
      final inativos = total - ativos;
      final filtrados = controller.produtosFiltrados.length;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              ProdutosPage.verdePoty,
              ProdutosPage.verdeEscuro,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: ProdutosPage.verdePoty.withOpacity(0.22),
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
                  Icons.inventory_2_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Resumo de Produtos',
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
                    titulo: 'Total',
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
                const SizedBox(width: 10),
                Expanded(
                  child: _ResumoBox(
                    titulo: 'Inativos',
                    valor: inativos.toString(),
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

class _PesquisaProdutosCard extends StatelessWidget {
  final ProdutosController controller;

  const _PesquisaProdutosCard({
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
          color: ProdutosPage.corTextoPrincipal,
        ),
        decoration: InputDecoration(
          hintText: 'Pesquisar por código, descrição, barras ou status...',
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: ProdutosPage.verdePoty,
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

class _ProdutosPainel extends StatelessWidget {
  final List<ProdutoModel> produtos;
  final ProdutosController controller;
  final bool isDesktop;
  final bool mostrarContainer;

  const _ProdutosPainel({
    required this.produtos,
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
                  color: ProdutosPage.verdePoty.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.local_drink_rounded,
                  color: ProdutosPage.verdePoty,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${produtos.length} produto(s) encontrado(s)',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: ProdutosPage.corTextoPrincipal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        if (produtos.isEmpty)
          _EstadoVazio(controller: controller)
        else if (isDesktop)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: produtos.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 132,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, index) {
              return _ProdutoCard(
                produto: produtos[index],
                controller: controller,
              );
            },
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: produtos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _ProdutoCard(
                produto: produtos[index],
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

class _ProdutoCard extends StatelessWidget {
  final ProdutoModel produto;
  final ProdutosController controller;

  const _ProdutoCard({
    required this.produto,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final ativo = produto.status;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => controller.abrirDetalhes(produto),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ativo ? Colors.white : const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: ativo
                  ? ProdutosPage.verdePoty.withOpacity(0.12)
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
              _ProdutoImagemLista(produto: produto),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      produto.descricao,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        color: ProdutosPage.corTextoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      produto.produtoId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Barras: ${produto.codigoBarras ?? '-'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w600,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: ativo
                          ? ProdutosPage.verdePoty.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      ativo ? 'Ativo' : 'Inativo',
                      style: TextStyle(
                        color: ativo ? ProdutosPage.verdePoty : Colors.red,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (controller.administradorLogado.value)
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: Colors.grey.shade400,
                      ),
                      onSelected: (value) {
                        if (value == 'editar') {
                          controller.editar(produto);
                        }

                        if (value == 'desativar') {
                          controller.desativar(produto);
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: 'editar',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 20),
                              SizedBox(width: 10),
                              Text('Editar'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'desativar',
                          child: Row(
                            children: [
                              Icon(
                                Icons.block_flipped,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(produto.status ? 'Desativar' : 'Ativar'),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey.shade400,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  final ProdutosController controller;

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
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              controller.termoPesquisa.value.isEmpty
                  ? 'Nenhum produto encontrado.'
                  : 'Sem resultados para a pesquisa.',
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

class _ProdutoImagemLista extends StatelessWidget {
  final ProdutoModel produto;

  const _ProdutoImagemLista({
    required this.produto,
  });

  @override
  Widget build(BuildContext context) {
    final imagem = produto.imagem?.toString();

    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: ProdutosPage.verdePoty.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: imagem != null && imagem.isNotEmpty
            ? Image.network(
          imagem,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.local_drink_rounded,
            color: ProdutosPage.verdePoty,
          ),
        )
            : const Icon(
          Icons.local_drink_rounded,
          color: ProdutosPage.verdePoty,
        ),
      ),
    );
  }
}