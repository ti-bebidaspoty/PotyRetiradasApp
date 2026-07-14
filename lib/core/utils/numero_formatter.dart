import 'package:intl/intl.dart';

class NumeroFormatter {
  NumeroFormatter._();

  static final NumberFormat _inteiroBrasileiro =
      NumberFormat.decimalPattern('pt_BR');

  static String quantidade(int valor) {
    return _inteiroBrasileiro.format(valor);
  }
}
