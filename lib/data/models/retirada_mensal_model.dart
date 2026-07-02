class ProdutoRetiradaRequestModel {
  final String produtoId;
  final int quantidade;
  ProdutoRetiradaRequestModel({
    required this.produtoId,
    required this.quantidade,
  });
  Map<String, dynamic> toJson() {
    return {'produtoId': produtoId, 'quantidade': quantidade};
  }
}

class CriarRetiradaMensalModel {
  final String anoMes;
  final int unidadeId;
  final String colaboradorId;
  final String usuarioId;
  final String? operador;
  final String? retiradoPor;
  final List<ProdutoRetiradaRequestModel> produtos;
  CriarRetiradaMensalModel({
    required this.anoMes,
    required this.unidadeId,
    required this.colaboradorId,
    required this.usuarioId,
    required this.operador,
    required this.retiradoPor,
    required this.produtos,
  });
  Map<String, dynamic> toJson() {
    return {
      'anoMes': anoMes,
      'unidadeId': unidadeId,
      'colaboradorId': colaboradorId,
      'usuarioId': usuarioId,
      'operador': operador,
      'retiradoPor': retiradoPor,
      'produtos': produtos.map((produto) => produto.toJson()).toList(),
    };
  }
}

class RetiradaMensalModel {
  final String retiradaMensalId;
  final String anoMes;
  final int unidadeId;
  final String colaboradorId;
  final String? colaboradorNome;
  final String usuarioId;
  final String? usuarioNome;
  final String operador;
  final DateTime? dataHora;
  final String? retiradoPor;
  final int quantidadeTotal;
  RetiradaMensalModel({
    required this.retiradaMensalId,
    required this.anoMes,
    required this.unidadeId,
    required this.colaboradorId,
    required this.colaboradorNome,
    required this.usuarioId,
    required this.usuarioNome,
    required this.operador,
    required this.dataHora,
    required this.retiradoPor,
    required this.quantidadeTotal,
  });
  factory RetiradaMensalModel.fromJson(Map<String, dynamic> json) {
    return RetiradaMensalModel(
      retiradaMensalId: json['retiradaMensalId']?.toString() ?? '',
      anoMes: json['anoMes']?.toString() ?? '',
      unidadeId: int.tryParse(json['unidadeId']?.toString() ?? '') ?? 0,
      colaboradorId: json['colaboradorId']?.toString() ?? '',
      colaboradorNome: json['colaboradorNome']?.toString(),
      usuarioId: json['usuarioId']?.toString() ?? '',
      usuarioNome: json['usuarioNome']?.toString(),
      operador: json['operador']?.toString() ?? '',
      dataHora: json['dataHora'] == null
          ? null
          : DateTime.tryParse(json['dataHora'].toString()),
      retiradoPor: json['retiradoPor']?.toString(),
      quantidadeTotal:
          int.tryParse(json['quantidadeTotal']?.toString() ?? '') ?? 0,
    );
  }
}
