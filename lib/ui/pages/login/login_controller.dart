import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:potyretiradasapp/data/models/response_model.dart';
import 'package:potyretiradasapp/data/services/autenticacao_service.dart';
import 'package:potyretiradasapp/routes/app_routes.dart';

import '../../../data/models/autenticacao_model.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final usuarioController = TextEditingController();
  final senhaController = TextEditingController();

  final _autenticacaoService = AutenticacaoService();

  final senhaVisivel = false.obs;
  final carregando = false.obs;
  final versaoApp = 'Versão'.obs;

  @override
  void onInit() {
    super.onInit();
    obterVersao();
  }

  @override
  void onClose() {
    usuarioController.dispose();
    senhaController.dispose();
    super.onClose();
  }

  Future<void> obterVersao() async {
    try {
      final info = await PackageInfo.fromPlatform();

      if (info.buildNumber.isNotEmpty) {
        versaoApp.value = 'Versão ${info.version}+${info.buildNumber}';
      } else {
        versaoApp.value = 'Versão ${info.version}';
      }
    } catch (_) {
      versaoApp.value = 'Versão indisponível';
    }
  }

  void alternarVisibilidadeSenha() {
    senhaVisivel.value = !senhaVisivel.value;
  }

  Future<void> entrar() async {
    final formValido = formKey.currentState?.validate() ?? false;

    if (!formValido) {
      return;
    }

    final usuario = usuarioController.text.trim().toLowerCase();
    final senha = senhaController.text.trim();

    try {
      FocusManager.instance.primaryFocus?.unfocus();

      carregando.value = true;

      final result = await _autenticacaoService.autenticar(
        usuario: usuario,
        senha: senha,
      );

      if (result is Success) {
        Get.offAllNamed(AppRoutes.home);
        return;
      }

      if (result is Failure<AutenticacaoModel>) {
        final failure = result;

        Get.snackbar(
          'Falha no login',
          failure.errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
          margin: const EdgeInsets.all(16),
        );
        return;
      }

      Get.snackbar(
        'Falha no login',
        'Não foi possível autenticar o usuário.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Erro',
        'Erro inesperado ao realizar login.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      carregando.value = false;
    }
  }
}