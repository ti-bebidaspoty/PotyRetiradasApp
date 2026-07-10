import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:potyretiradasapp/data/models/produto_model.dart';
import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/prefs.dart';
import 'package:potyretiradasapp/data/services/produto_service.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';

class ProdutosController extends GetxController {
  final _produtoService = ProdutoService();
  final _imagePicker = ImagePicker();

  final produtos = <ProdutoModel>[].obs;

  final carregando = false.obs;
  final salvando = false.obs;
  final administradorLogado = false.obs;

  final produtoSelecionado = Rxn<ProdutoModel>();
  final somenteVisualizacao = true.obs;

  final pesquisaController = TextEditingController();
  final produtoIdController = TextEditingController();
  final descricaoController = TextEditingController();
  final codigoBarrasController = TextEditingController();

  final termoPesquisa = ''.obs;
  final produtoAtivo = true.obs;

  final imagemBase64 = RxnString();
  final imagemBytes = Rxn<Uint8List>();

  List<ProdutoModel> get produtosFiltrados {
    final termo = termoPesquisa.value.trim().toLowerCase();

    if (termo.isEmpty) {
      return produtos;
    }

    return produtos.where((produto) {
      final statusTexto = produto.status ? 'ativo' : 'inativo';

      return produto.produtoId.toLowerCase().contains(termo) ||
          produto.descricao.toLowerCase().contains(termo) ||
          (produto.codigoBarras ?? '').toLowerCase().contains(termo) ||
          statusTexto.contains(termo);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    carregarDadosIniciais();
  }

  Future<void> carregarDadosIniciais() async {
    await carregarPermissao();
    await listar();
  }

  @override
  void onClose() {
    pesquisaController.dispose();
    produtoIdController.dispose();
    descricaoController.dispose();
    codigoBarrasController.dispose();
    super.onClose();
  }

  Future<void> carregarPermissao() async {
    final admin = await Prefs.getBool('administrador');
    administradorLogado.value = admin ?? false;
  }

  Future<void> listar() async {
    carregando.value = true;

    try {
      final result = await _produtoService.listarProdutos();

      if (result is Success<List<ProdutoModel>>) {
        produtos.value = result.data;
        return;
      }

      if (result is Failure<List<ProdutoModel>>) {
        produtos.clear();

        Get.snackbar(
          'Erro',
          result.errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );
      }
    } finally {
      carregando.value = false;
    }
  }

  void pesquisar(String value) {
    termoPesquisa.value = value;
  }

  void limparPesquisa() {
    pesquisaController.clear();
    termoPesquisa.value = '';
  }

  void novo() {
    if (!administradorLogado.value) {
      return;
    }

    produtoSelecionado.value = null;
    somenteVisualizacao.value = false;

    produtoIdController.clear();
    descricaoController.clear();
    codigoBarrasController.clear();

    produtoAtivo.value = true;
    imagemBase64.value = null;
    imagemBytes.value = null;

    Get.toNamed(AppRoutes.produtoForm);
  }

  void abrirDetalhes(ProdutoModel produto) {
    produtoSelecionado.value = produto;
    somenteVisualizacao.value = !administradorLogado.value;

    preencherFormulario(produto);

    Get.toNamed(AppRoutes.produtoForm);
  }

  void editar(ProdutoModel produto) {
    if (!administradorLogado.value) {
      return;
    }

    produtoSelecionado.value = produto;
    somenteVisualizacao.value = false;

    preencherFormulario(produto);

    Get.toNamed(AppRoutes.produtoForm);
  }

  void preencherFormulario(ProdutoModel produto) {
    produtoIdController.text = produto.produtoId;
    descricaoController.text = produto.descricao;
    codigoBarrasController.text = produto.codigoBarras ?? '';

    produtoAtivo.value = produto.status;
    imagemBase64.value = null;
    imagemBytes.value = null;
  }

  Future<void> selecionarImagem() async {
    if (somenteVisualizacao.value) {
      return;
    }

    final origem = await Get.bottomSheet<ImageSource>(
      SafeArea(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Imagem do Produto',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 16),

              ListTile(
                leading: const Icon(Icons.photo_camera_rounded),
                title: const Text(
                  'Tirar foto',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                onTap: () {
                  Get.back(result: ImageSource.camera);
                },
              ),

              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: const Text(
                  'Escolher da galeria',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                onTap: () {
                  Get.back(result: ImageSource.gallery);
                },
              ),

              const SizedBox(height: 8),

              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );

    if (origem == null) {
      return;
    }

    final imagem = await _imagePicker.pickImage(
      source: origem,
      imageQuality: 45,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (imagem == null) {
      return;
    }

    final bytes = await imagem.readAsBytes();

    final extensao = imagem.path.toLowerCase();

    String mimeType = 'image/jpeg';

    if (extensao.endsWith('.png')) {
      mimeType = 'image/png';
    } else if (extensao.endsWith('.webp')) {
      mimeType = 'image/webp';
    } else if (extensao.endsWith('.jpg') || extensao.endsWith('.jpeg')) {
      mimeType = 'image/jpeg';
    }

    final base64Imagem = base64Encode(bytes);

    imagemBytes.value = bytes;
    imagemBase64.value = 'data:$mimeType;base64,$base64Imagem';
  }

  Future<void> abrirLeitorCodigoBarras() async {
    if (somenteVisualizacao.value) {
      return;
    }

    final codigoAnterior = codigoBarrasController.text;
    final leitorController = TextEditingController();
    final focusNode = FocusNode();

    final codigoConfirmado = await Get.dialog<String>(
      AlertDialog(
        title: const Text('Bipar código de barras'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Deixe este campo selecionado e faça a bipagem no celular.',
            ),
            const SizedBox(height: 14),
            TextField(
              controller: leitorController,
              focusNode: focusNode,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.none,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Código lido',
                prefixIcon: Icon(Icons.barcode_reader),
                border: OutlineInputBorder(),
              ),

              onSubmitted: (_) {
                focusNode.requestFocus();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back<String>(result: null);
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final codigo = leitorController.text.trim();

              if (codigo.isEmpty) {
                _mostrarAviso('Bipe ou informe um código antes de confirmar.');
                return;
              }

              Get.back<String>(result: codigo);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    leitorController.dispose();
    focusNode.dispose();

    if (codigoConfirmado == null) {
      codigoBarrasController.text = codigoAnterior;
      return;
    }

    definirCodigoBarras(codigoConfirmado);
  }

  void definirCodigoBarras(String value) {
    final codigo = value.trim();

    if (codigo.isEmpty) {
      return;
    }

    codigoBarrasController.text = codigo;

    Get.snackbar(
      'Código lido',
      codigo,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade900,
    );
  }

  Future<void> salvar() async {
    if (!administradorLogado.value || somenteVisualizacao.value) {
      return;
    }

    final criando = produtoSelecionado.value == null;

    final produtoId = produtoIdController.text.trim().toUpperCase();
    final descricao = descricaoController.text.trim();
    final codigoBarras = codigoBarrasController.text.trim();

    if (criando && produtoId.isEmpty) {
      _mostrarAviso('Informe o código do produto.');
      return;
    }

    if (criando && produtoId.length > 8) {
      _mostrarAviso(
        'O código do produto deve possuir no máximo 8 caracteres.',
      );
      return;
    }

    if (descricao.isEmpty) {
      _mostrarAviso('Informe a descrição.');
      return;
    }

    final model = ProdutoFormModel(
      produtoId: produtoId,
      descricao: descricao,
      status: produtoAtivo.value,
      codigoBarras: codigoBarras.isEmpty ? null : codigoBarras,
      imagemBase64: imagemBase64.value,
    );

    salvando.value = true;

    try {
      if (criando) {
        final result = await _produtoService.criar(model);

        if (result is Success<ProdutoModel>) {
          await listar();

          await _fecharSnackbarAntesDeVoltar();

          Get.back();

          Get.snackbar(
            'Sucesso',
            'Produto criado com sucesso.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade900,
          );

          return;
        }

        if (result is Failure<ProdutoModel>) {
          _mostrarErro(result.errorMessage);
          return;
        }
      } else {
        final result = await _produtoService.editar(
          produtoSelecionado.value!.produtoId,
          model,
        );

        if (result is Success<void>) {
          await listar();

          await _fecharSnackbarAntesDeVoltar();

          Get.back();

          Get.snackbar(
            'Sucesso',
            'Produto atualizado com sucesso.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade900,
          );

          return;
        }

        if (result is Failure<void>) {
          _mostrarErro(result.errorMessage);
          return;
        }
      }
    } finally {
      salvando.value = false;
    }
  }

  Future<void> desativar(ProdutoModel produto) async {
    if (!administradorLogado.value) {
      return;
    }

    final confirmou = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Desativar produto'),
        content: Text('Deseja desativar o produto ${produto.descricao}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Desativar'),
          ),
        ],
      ),
    );

    if (confirmou != true) {
      return;
    }

    final result = await _produtoService.desativar(produto.produtoId);

    if (result is Success<void>) {
      await listar();

      Get.snackbar(
        'Sucesso',
        'Produto desativado com sucesso.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );

      return;
    }

    if (result is Failure<void>) {
      _mostrarErro(result.errorMessage);
    }
  }

  void _mostrarAviso(String mensagem) {
    Get.snackbar(
      'Atenção',
      mensagem,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange.shade100,
      colorText: Colors.orange.shade900,
    );
  }

  void _mostrarErro(String mensagem) {
    Get.snackbar(
      'Erro',
      mensagem,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
    );
  }

  Future<void> _fecharSnackbarAntesDeVoltar() async {
    if (Get.isSnackbarOpen) {
      await Get.closeCurrentSnackbar();
    }
  }
}
