import 'package:get/get.dart';

import 'package:potyretiradasapp/routes/app_routes.dart';

import 'package:potyretiradasapp/ui/pages/login/login_page.dart';
import 'package:potyretiradasapp/ui/pages/home/home_page.dart';

import 'package:potyretiradasapp/ui/pages/retiradas/nova_retirada_page.dart';
import 'package:potyretiradasapp/ui/pages/retiradas/historico_retiradas_page.dart';

import 'package:potyretiradasapp/ui/pages/unidades/unidades_controller.dart';
import 'package:potyretiradasapp/ui/pages/unidades/unidade_form_page.dart';
import 'package:potyretiradasapp/ui/pages/colaboradores/colaboradores_page.dart';
import 'package:potyretiradasapp/ui/pages/usuarios/usuarios_page.dart';
import 'package:potyretiradasapp/ui/pages/produtos/produtos_page.dart';
import 'package:potyretiradasapp/ui/pages/tipos/tipos_page.dart';
import 'package:potyretiradasapp/ui/pages/configuracoes_mensais/configuracoes_mensais_page.dart';

import 'package:potyretiradasapp/ui/pages/login/login_controller.dart';

import '../ui/pages/colaboradores/colaborador_form.dart';
import '../ui/pages/colaboradores/colaboradores_controller.dart';
import '../ui/pages/configuracoes_mensais/configuracao_mensal_form_page.dart';
import '../ui/pages/configuracoes_mensais/configuracoes_mensais_controller.dart';
import '../ui/pages/retiradas/colaboradores_sem_retirada_controller.dart';
import '../ui/pages/retiradas/colaboradores_sem_retirada_page.dart';
import '../ui/pages/retiradas/editar_retirada_controller.dart';
import '../ui/pages/retiradas/editar_retirada_page.dart';
import '../ui/pages/home/home_controller.dart';
import '../ui/pages/produtos/produto_form.dart';
import '../ui/pages/produtos/produtos_controller.dart';
import '../ui/pages/retiradas/historico_retiradas_controller.dart';
import '../ui/pages/retiradas/nova_retirada_controller.dart';
import '../ui/pages/tipos/tipo_form_page.dart';
import '../ui/pages/tipos/tipos_controller.dart';
import '../ui/pages/unidades/unidades_page.dart';
import '../ui/pages/usuarios/usuario_form_page.dart';
import '../ui/pages/usuarios/usuarios_controller.dart';

abstract class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(() => LoginController());
      }),
    ),

    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<HomeController>(() => HomeController());
      }),
    ),

    GetPage(
      name: AppRoutes.novaRetirada,
      page: () => const NovaRetiradaPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<NovaRetiradaController>(() => NovaRetiradaController());
      }),
    ),

    GetPage(
      name: AppRoutes.historicoRetiradas,
      page: () => const HistoricoRetiradasPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<HistoricoRetiradasController>(
              () => HistoricoRetiradasController(),
        );
      }),
    ),

    GetPage(
      name: AppRoutes.unidades,
      page: () => const UnidadesPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<UnidadesController>(() => UnidadesController());
      }),
    ),
    GetPage(name: AppRoutes.unidadeForm, page: () => const UnidadeFormPage()),

    GetPage(
      name: AppRoutes.colaboradores,
      page: () => const ColaboradoresPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ColaboradoresController>(() => ColaboradoresController());
      }),
    ),
    GetPage(
      name: AppRoutes.colaboradorForm,
      page: () => const ColaboradorFormPage(),
    ),

    GetPage(
      name: AppRoutes.usuarios,
      page: () => const UsuariosPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<UsuariosController>(() => UsuariosController());
      }),
    ),
    GetPage(name: AppRoutes.usuarioForm, page: () => const UsuarioFormPage()),

    GetPage(
      name: AppRoutes.produtos,
      page: () => const ProdutosPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ProdutosController>(() => ProdutosController());
      }),
    ),
    GetPage(name: AppRoutes.produtoForm, page: () => const ProdutoFormPage()),

    GetPage(
      name: AppRoutes.tipos,
      page: () => const TiposPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<TiposController>(() => TiposController());
      }),
    ),
    GetPage(name: AppRoutes.tipoForm, page: () => const TipoFormPage()),

    GetPage(
      name: AppRoutes.configuracoesMensais,
      page: () => const ConfiguracoesMensaisPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ConfiguracoesMensaisController>(
          () => ConfiguracoesMensaisController(),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.configuracaoMensalForm,
      page: () => const ConfiguracaoMensalFormPage(),
    ),

    GetPage(
      name: '${AppRoutes.editarRetirada}/:retiradaMensalId',
      page: () => const EditarRetiradaPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<EditarRetiradaController>(
          () => EditarRetiradaController(),
        );
      }),
    ),

    GetPage(
      name: AppRoutes.colaboradoresSemRetirada,
      page: () => const ColaboradoresSemRetiradaPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ColaboradoresSemRetiradaController>(
          () => ColaboradoresSemRetiradaController(),
        );
      }),
    ),
  ];
}
