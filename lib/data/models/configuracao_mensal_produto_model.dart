class ConfiguracaoMensalProdutoModel {
  final String configuracaoMensalId;
  final String anoMes;
  final int unidadeId;
  final String? unidadeDescricao;
  final String produtoId;
  final String? produtoDescricao;
  final int minimo;
  final int maximo;
  ConfiguracaoMensalProdutoModel({
    required this.configuracaoMensalId,
    required this.anoMes,
    required this.unidadeId,
    required this.unidadeDescricao,
    required this.produtoId,
    required this.produtoDescricao,
    required this.minimo,
    required this.maximo,
  });
  factory ConfiguracaoMensalProdutoModel.fromJson(Map<String, dynamic> json) {
    return ConfiguracaoMensalProdutoModel(
      configuracaoMensalId: json['configuracaoMensalId']?.toString() ?? '',
      anoMes: json['anoMes']?.toString() ?? '',
      unidadeId: int.tryParse(json['unidadeId']?.toString() ?? '') ?? 0,
      unidadeDescricao: json['unidadeDescricao']?.toString(),
      produtoId: json['produtoId']?.toString() ?? '',
      produtoDescricao: json['produtoDescricao']?.toString(),
      minimo: int.tryParse(json['minimo']?.toString() ?? '') ?? 0,
      maximo: int.tryParse(json['maximo']?.toString() ?? '') ?? 0,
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

class ConfiguracaoMensalProdutoFormModel {
  final String anoMes;
  final int unidadeId;
  final String produtoId;
  final int minimo;
  final int maximo;
  ConfiguracaoMensalProdutoFormModel({
    required this.anoMes,
    required this.unidadeId,
    required this.produtoId,
    required this.minimo,
    required this.maximo,
  });
  Map<String, dynamic> toJson() {
    return {
      'anoMes': anoMes,
      'unidadeId': unidadeId,
      'produtoId': produtoId,
      'minimo': minimo,
      'maximo': maximo,
    };
  }
}
