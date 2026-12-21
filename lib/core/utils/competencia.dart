/// Competência AAAAMM: 01 a 12 = mês civil; 13 = Extra anual.
/// Nunca converta a competência 13 em DateTime.
class Competencia {
  Competencia._();

  static const anoMinimo = 2000;
  static const anoMaximo = 2100;
  static const meses = <String>[
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
    '13º Extra',
  ];
  static const mesesAbreviados = <String>[
    'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
    'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez', '13º Extra',
  ];

  static bool valida(String valor) {
    final texto = valor.trim();
    if (!RegExp(r'^[0-9]{6}$').hasMatch(texto)) return false;
    final ano = int.parse(texto.substring(0, 4));
    final mes = int.parse(texto.substring(4));
    return ano >= anoMinimo && ano <= anoMaximo &&
        mes >= 1 && mes <= meses.length;
  }

  static String montar(int ano, int mes) {
    final valor = '$ano${mes.toString().padLeft(2, '0')}';
    if (!valida(valor)) {
      throw ArgumentError.value(valor, 'competencia', 'Competência inválida');
    }
    return valor;
  }

  static String atual() {
    final hoje = DateTime.now();
    return montar(hoje.year, hoje.month);
  }

  static String formatar(String valor, {bool porExtenso = false}) {
    final texto = valor.trim();
    if (!valida(texto)) return texto;
    final ano = texto.substring(0, 4);
    final mes = int.parse(texto.substring(4));
    if (mes == 13 || porExtenso) return '${meses[mes - 1]} / $ano';
    return '${mes.toString().padLeft(2, '0')}/$ano';
  }
}
