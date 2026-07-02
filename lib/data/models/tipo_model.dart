class TipoModel {
  final String tipoId;
  final String descricao;
  final int quantidadeRetirada;
  TipoModel({
    required this.tipoId,
    required this.descricao,
    required this.quantidadeRetirada,
  });
  factory TipoModel.fromJson(Map<String, dynamic> json) {
    return TipoModel(
      tipoId: json['tipoId']?.toString() ?? '',
      descricao: json['descricao']?.toString() ?? '',
      quantidadeRetirada:
          int.tryParse(json['quantidadeRetirada']?.toString() ?? '') ?? 0,
    );
  }
}

class TipoFormModel {
  final String descricao;
  final int quantidadeRetirada;
  TipoFormModel({required this.descricao, required this.quantidadeRetirada});
  Map<String, dynamic> toJson() {
    return {'descricao': descricao, 'quantidadeRetirada': quantidadeRetirada};
  }
}
