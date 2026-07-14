abstract class AppRoutes {
  static const login = '/login';
  static const home = '/home';

  static const novaRetirada = '/retiradas/nova';
  static const historicoRetiradas = '/retiradas/historico';

  static const unidades = '/unidades';
  static const unidadeForm = '/unidades/form';

  static const colaboradores = '/colaboradores';
  static const colaboradorForm = '/colaboradores/form';

  static const usuarios = '/usuarios';
  static const usuarioForm = '/usuarios/form';

  static const produtos = '/produtos';
  static const produtoForm = '/produtos/form';

  static const tipos = '/tipos';
  static const tipoForm = '/tipos/form';

  static const configuracoesMensais = '/configuracoes-mensais';
  static const configuracaoMensalForm = '/configuracoes-mensais/form';

  static const editarRetirada = '/retiradas/editar';

  static const colaboradoresSemRetirada = '/colaboradores-sem-retirada';

  /// Constrói a URL com o ID para navegar para a tela de edição.
  static String editarRetiradaComId(String id) => '$editarRetirada/$id';
}
