class UsuarioModel {
  final String usuarioId;
  final String nome;
  final String usuario;
  final bool administrador;
  final bool status;
  final int unidadeId;
  UsuarioModel({
    required this.usuarioId,
    required this.nome,
    required this.usuario,
    required this.administrador,
    required this.status,
    required this.unidadeId,
  });
  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      usuarioId: json['usuarioId']?.toString() ?? '',
      nome: json['nome']?.toString() ?? '',
      usuario: json['usuario']?.toString() ?? '',
      administrador: json['administrador'] == true,
      status: json['status'] == true,
      unidadeId: int.tryParse(json['unidadeId']?.toString() ?? '') ?? 0,
    );
  }
}

class UsuarioFormModel {
  final String nome;
  final String usuario;
  final String? senha;
  final bool administrador;
  final bool status;
  final int unidadeId;
  UsuarioFormModel({
    required this.nome,
    required this.usuario,
    required this.senha,
    required this.administrador,
    required this.status,
    required this.unidadeId,
  });
  Map<String, dynamic> toJson({required bool criando}) {
    final data = <String, dynamic>{
      'nome': nome,
      'usuario': usuario,
      'administrador': administrador,
      'status': status,
      'unidadeId': unidadeId,
    };
    if (criando || (senha != null && senha!.trim().isNotEmpty)) {
      data['senha'] = senha;
    }
    return data;
  }
}
