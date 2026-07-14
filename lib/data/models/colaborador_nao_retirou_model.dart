class ColaboradorNaoRetirouModel {
  final String colaboradorId;
  final String? colaboradorNome;
  final int unidadeId;
  final String? unidadeDescricao;

  ColaboradorNaoRetirouModel({
    required this.colaboradorId,
    required this.colaboradorNome,
    required this.unidadeId,
    required this.unidadeDescricao,
  });

  factory ColaboradorNaoRetirouModel.fromJson(Map<String, dynamic> json) {
    return ColaboradorNaoRetirouModel(
      colaboradorId: json['colaboradorId']?.toString() ?? '',
      colaboradorNome: json['colaboradorNome']?.toString(),
      unidadeId:
          int.tryParse(json['unidadeId']?.toString() ?? '') ?? 0,
      unidadeDescricao: json['unidadeDescricao']?.toString(),
    );
  }
}
