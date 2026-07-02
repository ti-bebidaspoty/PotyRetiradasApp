class ProdutoConfiguradoMesModel {
  final String configuracaoMensalId;
  final String produtoId;
  final String produtoDescricao;
  final String? codigoBarras;
  final String? imagem;
  final int minimo;
  final int maximo;
  ProdutoConfiguradoMesModel({
    required this.configuracaoMensalId,
    required this.produtoId,
    required this.produtoDescricao,
    required this.codigoBarras,
    required this.imagem,
    required this.minimo,
    required this.maximo,
  });
  factory ProdutoConfiguradoMesModel.fromJson(Map<String, dynamic> json) {
    return ProdutoConfiguradoMesModel(
      configuracaoMensalId: json['configuracaoMensalId']?.toString() ?? '',
      produtoId: json['produtoId']?.toString() ?? '',
      produtoDescricao: json['produtoDescricao']?.toString() ?? '',
      codigoBarras: json['codigoBarras']?.toString(),
      imagem: json['imagem']?.toString(),
      minimo: int.tryParse(json['minimo']?.toString() ?? '') ?? 0,
      maximo: int.tryParse(json['maximo']?.toString() ?? '') ?? 0,
    );
  }
}
