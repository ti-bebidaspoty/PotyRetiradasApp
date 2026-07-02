class AutenticacaoModel {
  final String token;
  final DateTime? expiraEm;
  final UsuarioAutenticadoModel usuario;
  AutenticacaoModel({
    required this.token,
    required this.expiraEm,
    required this.usuario,
  });
  factory AutenticacaoModel.fromJson(Map<String, dynamic> json) {
    return AutenticacaoModel(
      token: json['token']?.toString() ?? '',
      expiraEm: json['expiraEm'] == null
          ? null
          : DateTime.tryParse(json['expiraEm'].toString()),
      usuario: UsuarioAutenticadoModel.fromJson(
        (json['usuario'] as Map?)?.cast<String, dynamic>() ?? {},
      ),
    );
  }
}

class UsuarioAutenticadoModel {
  final String usuarioId;
  final String nome;
  final String login;
  final bool administrador;
  final int unidadeId;
  UsuarioAutenticadoModel({
    required this.usuarioId,
    required this.nome,
    required this.login,
    required this.administrador,
    required this.unidadeId,
  });
  factory UsuarioAutenticadoModel.fromJson(Map<String, dynamic> json) {
    return UsuarioAutenticadoModel(
      usuarioId: json['usuarioId']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      login: json['login']?.toString() ?? '',
      administrador: json['administrador'] == true,
      unidadeId: int.tryParse(json['unidadeId']?.toString() ?? '') ?? 0,
    );
  }
}
