class ColaboradorModel {
  final String colaboradorId;
  final int? codigoAlternativo;
  final String nome;
  final int unidadeId;
  final String tipoId;
  final String? tipoDescricao;
  final bool status;
  ColaboradorModel({
    required this.colaboradorId,
    required this.codigoAlternativo,
    required this.nome,
    required this.unidadeId,
    required this.tipoId,
    required this.tipoDescricao,
    required this.status,
  });
  factory ColaboradorModel.fromJson(Map<String, dynamic> json) {
    return ColaboradorModel(
      colaboradorId: json['colaboradorId']?.toString() ?? '',
      codigoAlternativo: json['codigoAlternativo'] == null
          ? null
          : int.tryParse(json['codigoAlternativo'].toString()),
      nome: json['nome']?.toString() ?? '',
      unidadeId: int.tryParse(json['unidadeId']?.toString() ?? '') ?? 0,
      tipoId: json['tipoId']?.toString() ?? '',
      tipoDescricao: json['tipoDescricao']?.toString(),
      status: json['status'] == true,
    );
  }
}

class ColaboradorFormModel {
  final int? codigoAlternativo;
  final String nome;
  final int unidadeId;
  final String tipoId;
  final bool status;
  ColaboradorFormModel({
    required this.codigoAlternativo,
    required this.nome,
    required this.unidadeId,
    required this.tipoId,
    required this.status,
  });
  Map<String, dynamic> toJson() {
    return {
      'codigoAlternativo': codigoAlternativo,
      'nome': nome,
      'unidadeId': unidadeId,
      'tipoId': tipoId,
      'status': status,
    };
  }
}
