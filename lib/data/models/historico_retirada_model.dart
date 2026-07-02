class HistoricoRetiradaModel {
  final String retiradaMensalId;
  final String anoMes;
  final int unidadeId;
  final String? unidadeDescricao;
  final String colaboradorId;
  final String? colaboradorNome;
  final String usuarioId;
  final String? usuarioNome;
  final String operador;
  final DateTime? dataHora;
  final String? retiradoPor;
  final int quantidadeTotal;
  final List<ProdutoHistoricoRetiradaModel> produtos;

  HistoricoRetiradaModel({
    required this.retiradaMensalId,
    required this.anoMes,
    required this.unidadeId,
    required this.unidadeDescricao,
    required this.colaboradorId,
    required this.colaboradorNome,
    required this.usuarioId,
    required this.usuarioNome,
    required this.operador,
    required this.dataHora,
    required this.retiradoPor,
    required this.quantidadeTotal,
    required this.produtos,
  });

  factory HistoricoRetiradaModel.fromJson(Map<String, dynamic> json) {
    final produtosJson = (json['produtos'] as List?) ?? [];

    return HistoricoRetiradaModel(
      retiradaMensalId: json['retiradaMensalId']?.toString() ?? '',
      anoMes: json['anoMes']?.toString() ?? '',
      unidadeId: int.tryParse(json['unidadeId']?.toString() ?? '') ?? 0,
      unidadeDescricao: json['unidadeDescricao']?.toString(),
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
      produtos: produtosJson
          .map(
            (item) => ProdutoHistoricoRetiradaModel.fromJson(
          (item as Map).cast<String, dynamic>(),
        ),
      )
          .toList(),
    );
  }

  String get anoMesFormatado {
    if (anoMes.length != 6) {
      return anoMes;
    }

    final ano = anoMes.substring(0, 4);
    final mes = anoMes.substring(4, 6);

    return '$mes/$ano';
  }
}

class ProdutoHistoricoRetiradaModel {
  final String retiradaMensalProdutoId;
  final String produtoId;
  final String? produtoDescricao;
  final int quantidade;

  ProdutoHistoricoRetiradaModel({
    required this.retiradaMensalProdutoId,
    required this.produtoId,
    required this.produtoDescricao,
    required this.quantidade,
  });

  factory ProdutoHistoricoRetiradaModel.fromJson(Map<String, dynamic> json) {
    return ProdutoHistoricoRetiradaModel(
      retiradaMensalProdutoId:
      json['retiradaMensalProdutoId']?.toString() ?? '',
      produtoId: json['produtoId']?.toString() ?? '',
      produtoDescricao: json['produtoDescricao']?.toString(),
      quantidade: int.tryParse(json['quantidade']?.toString() ?? '') ?? 0,
    );
  }
}

class ProdutoResumoHistoricoModel {
  final String produtoId;
  final String? produtoDescricao;
  final int quantidadeTotal;

  ProdutoResumoHistoricoModel({
    required this.produtoId,
    required this.produtoDescricao,
    required this.quantidadeTotal,
  });

  ProdutoResumoHistoricoModel copyWith({
    int? quantidadeTotal,
  }) {
    return ProdutoResumoHistoricoModel(
      produtoId: produtoId,
      produtoDescricao: produtoDescricao,
      quantidadeTotal: quantidadeTotal ?? this.quantidadeTotal,
    );
  }
}