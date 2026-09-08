import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:potyretiradasapp/core/utils/numero_formatter.dart';
import 'package:potyretiradasapp/data/models/configuracao_mensal_produto_model.dart';

class RelatorioConfiguracoesMensaisPdfService {
  static const _verdePoty = PdfColor(27 / 255, 143 / 255, 58 / 255);
  static const _verdeClaro = PdfColor(232 / 255, 245 / 255, 233 / 255);

  Future<Uint8List> gerarRelatorioMensal({
    required String anoMes,
    required String anoMesFormatado,
    required String unidadeDescricao,
    required List<ConfiguracaoMensalProdutoModel> configuracoes,
  }) async {
    final doc = pw.Document();

    final agora = DateTime.now();
    final dataGeracao = _formatarDataHora(agora);

    final totalMinimo = configuracoes.fold<int>(
      0,
      (acc, c) => acc + c.minimo,
    );
    final totalMaximo = configuracoes.fold<int>(
      0,
      (acc, c) => acc + c.maximo,
    );

    pw.MemoryImage? logo;
    try {
      final logoData = await rootBundle.load('assets/images/logos/logo.png');
      logo = pw.MemoryImage(logoData.buffer.asUint8List());
    } catch (_) {
      // Prossegue sem o logo caso não esteja disponível.
    }

    final tableData = configuracoes.map((c) {
      return <dynamic>[
        c.produtoDescricao ?? c.produtoId,
        NumeroFormatter.quantidade(c.minimo),
        NumeroFormatter.quantidade(c.maximo),
      ];
    }).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 40),
        header: (_) => _construirCabecalho(
          anoMesFormatado: anoMesFormatado,
          unidadeDescricao: unidadeDescricao,
          dataGeracao: dataGeracao,
          logo: logo,
        ),
        footer: _construirRodape,
        build: (context) => [
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            context: context,
            headers: [
              'Produto',
              'Mínimo',
              'Máximo',
            ],
            data: tableData,
            headerDecoration: const pw.BoxDecoration(color: _verdePoty),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerRight,
              2: pw.Alignment.centerRight,
            },
            columnWidths: {
              0: const pw.FlexColumnWidth(5),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
            },
            oddRowDecoration: const pw.BoxDecoration(
              color: PdfColors.grey100,
            ),
            border: pw.TableBorder.all(
              color: PdfColors.grey300,
              width: 0.5,
            ),
            cellStyle: pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 24),
          _construirTotais(
            configuracoes.length,
            totalMinimo,
            totalMaximo,
          ),
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _construirCabecalho({
    required String anoMesFormatado,
    required String unidadeDescricao,
    required String dataGeracao,
    required pw.MemoryImage? logo,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 14),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: _verdePoty, width: 2),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          if (logo != null) ...[
            pw.Image(logo, width: 52, height: 52, fit: pw.BoxFit.contain),
            pw.SizedBox(width: 14),
          ],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'RELATÓRIO DE CONFIGURAÇÕES MENSAIS',
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                    color: _verdePoty,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Referência: $anoMesFormatado',
                  style: pw.TextStyle(fontSize: 10),
                ),
                pw.Text(
                  'Unidade: $unidadeDescricao',
                  style: pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'Gerado em:',
                style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
              ),
              pw.Text(
                dataGeracao,
                style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _construirRodape(pw.Context context) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Poty Retiradas',
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
          pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }

  pw.Widget _construirTotais(
    int totalProdutos,
    int totalMinimo,
    int totalMaximo,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: const pw.BoxDecoration(
        color: _verdeClaro,
        border: pw.Border.fromBorderSide(
          pw.BorderSide(color: _verdePoty, width: 0.5),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Totais do Relatório',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: _verdePoty,
            ),
          ),
          pw.SizedBox(height: 8),
          _linhaTotal(
            'Produtos configurados:',
            NumeroFormatter.quantidade(totalProdutos),
          ),
          pw.SizedBox(height: 4),
          _linhaTotal(
            'Somatório dos mínimos:',
            NumeroFormatter.quantidade(totalMinimo),
          ),
          pw.SizedBox(height: 4),
          _linhaTotal(
            'Somatório dos máximos:',
            NumeroFormatter.quantidade(totalMaximo),
          ),
        ],
      ),
    );
  }

  pw.Widget _linhaTotal(String label, String valor) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          valor,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
            color: _verdePoty,
          ),
        ),
      ],
    );
  }

  String _formatarDataHora(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final ano = data.year.toString();
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');
    return '$dia/$mes/$ano $hora:$minuto';
  }
}
