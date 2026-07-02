class UnidadeModel {
  final int unidadeId;
  final String descricao;
  final bool status;
  UnidadeModel({
    required this.unidadeId,
    required this.descricao,
    required this.status,
  });
  factory UnidadeModel.fromJson(Map<String, dynamic> json) {
    return UnidadeModel(
      unidadeId: int.tryParse(json['unidadeId']?.toString() ?? '') ?? 0,
      descricao: json['descricao']?.toString() ?? '',
      status: json['status'] == true,
    );
  }
}

class UnidadeFormModel {
  final int unidadeId;
  final String descricao;
  final bool status;
  UnidadeFormModel({
    required this.unidadeId,
    required this.descricao,
    required this.status,
  });
  Map<String, dynamic> toJson({required bool criando}) {
    if (criando) {
      return {'unidadeId': unidadeId, 'descricao': descricao, 'status': status};
    }
    return {'descricao': descricao, 'status': status};
  }
}
