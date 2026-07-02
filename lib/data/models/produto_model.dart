class ProdutoModel {
  final String produtoId;
  final String descricao;
  final bool status;
  final String? codigoBarras;
  final String? imagem;
  ProdutoModel({
    required this.produtoId,
    required this.descricao,
    required this.status,
    required this.codigoBarras,
    required this.imagem,
  });
  factory ProdutoModel.fromJson(Map<String, dynamic> json) {
    return ProdutoModel(
      produtoId: json['produtoId']?.toString() ?? '',
      descricao: json['descricao']?.toString() ?? '',
      status: json['status'] == true,
      codigoBarras: json['codigoBarras']?.toString(),
      imagem: json['imagem']?.toString(),
    );
  }
}

class ProdutoFormModel {
  final String produtoId;
  final String descricao;
  final bool status;
  final String? codigoBarras;
  final String? imagemBase64;
  ProdutoFormModel({
    required this.produtoId,
    required this.descricao,
    required this.status,
    required this.codigoBarras,
    required this.imagemBase64,
  });
  Map<String, dynamic> toJson({required bool criando}) {
    final data = <String, dynamic>{
      'descricao': descricao,
      'status': status,
      'codigoBarras': codigoBarras,
    };
    if (criando) {
      data['produtoId'] = produtoId;
    }
    if (imagemBase64 != null && imagemBase64!.trim().isNotEmpty) {
      data['imagem'] = imagemBase64;
    }
    return data;
  }
}
