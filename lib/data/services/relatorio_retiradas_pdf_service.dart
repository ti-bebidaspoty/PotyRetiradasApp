import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:potyretiradasapp/core/utils/numero_formatter.dart';
import 'package:potyretiradasapp/data/models/historico_retirada_model.dart';

class RelatorioRetiradasPdfService {
  static const _verdePoty = PdfColor(27 / 255, 143 / 255, 58 / 255);
  static const _verdeClaro = PdfColor(232 / 255, 245 / 255, 233 / 255);

  Future<Uint8List> gerarRelatorioMensal({
    required String anoMes,
    required String anoMesFormatado,
    required String unidadeDescricao,
    required List<ProdutoResumoHistoricoModel> produtos,
    required int Function(String?) unidadesPorPacote,
    String? periodoFormatado,
    Map<DateTime, List<ProdutoResumoHistoricoModel>>? produtosPorDia,
  }) async {
    final doc = pw.Document();

    final agora = DateTime.now();
    final dataGeracao = _formatarDataHora(agora);

    final totalPacotes = produtos.fold<int>(
      0,
          (acc, p) => acc + p.quantidadeTotal,
    );
    final totalUnidades = produtos.fold<int>(
      0,
          (acc, p) =>
      acc + p.quantidadeTotal * unidadesPorPacote(p.produtoDescricao),
    );

    pw.MemoryImage? logo;
    try {
      final logoData = await rootBundle.load('assets/images/logos/logo.png');
      logo = pw.MemoryImage(logoData.buffer.asUint8List());
    } catch (_) {
      // Prossegue sem o logo caso não esteja disponível.
    }

    final tableData = produtos.map((p) {
      final unidadesPacote = unidadesPorPacote(p.produtoDescricao);
      return <dynamic>[
        p.produtoDescricao ?? p.produtoId,
        NumeroFormatter.quantidade(p.quantidadeTotal),
        NumeroFormatter.quantidade(unidadesPacote),
        NumeroFormatter.quantidade(p.quantidadeTotal * unidadesPacote),
      ];
    }).toList();

    doc.addPage(
      pw.MultiPage(
        maxPages: produtosPorDia == null ? 20 : 1000,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 40),
        header: (_) => _construirCabecalho(
          anoMesFormatado: anoMesFormatado,
          unidadeDescricao: unidadeDescricao,
          dataGeracao: dataGeracao,
          logo: logo,
          periodoFormatado: periodoFormatado,
        ),
        footer: _construirRodape,
        build: (context) => [
          pw.SizedBox(height: 18),
          if (produtosPorDia != null) ...[
            for (final dia in produtosPorDia.entries) ...[
              pw.Text(
                '${dia.key.day.toString().padLeft(2, '0')}/'
                    '${dia.key.month.toString().padLeft(2, '0')}/${dia.key.year}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold,
                    color: _verdePoty, fontSize: 12),
              ),
              pw.SizedBox(height: 5),
              pw.TableHelper.fromTextArray(
                context: context,
                headers: [
                  'Produto - ${dia.key.day.toString().padLeft(2, '0')}/'
                      '${dia.key.month.toString().padLeft(2, '0')}/${dia.key.year}',
                  'Pacotes', 'Unid./Pacote', 'Total Unidades',
                ],
                data: [
                  for (final p in dia.value)
                    [p.produtoDescricao ?? p.produtoId,
                      NumeroFormatter.quantidade(p.quantidadeTotal),
                      NumeroFormatter.quantidade(unidadesPorPacote(p.produtoDescricao)),
                      NumeroFormatter.quantidade(p.quantidadeTotal * unidadesPorPacote(p.produtoDescricao))],
                  ['Total do dia',
                    NumeroFormatter.quantidade(dia.value.fold<int>(0, (t, p) => t + p.quantidadeTotal)),
                    '-',
                    NumeroFormatter.quantidade(dia.value.fold<int>(0, (t, p) => t + p.quantidadeTotal * unidadesPorPacote(p.produtoDescricao)))],
                ],
                headerDecoration: const pw.BoxDecoration(color: _verdePoty),
                headerStyle: pw.TextStyle(color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold, fontSize: 10),
                cellStyle: pw.TextStyle(fontSize: 10),
                cellAlignments: {0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight},
                columnWidths: {0: const pw.FlexColumnWidth(4),
                  1: const pw.FlexColumnWidth(2), 2: const pw.FlexColumnWidth(2),
                  3: const pw.FlexColumnWidth(2)},
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              ),
              pw.SizedBox(height: 16),
            ],
            pw.Text('Resumo consolidado do período',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold,
                    color: _verdePoty, fontSize: 13)),
            pw.SizedBox(height: 8),
          ],
          pw.TableHelper.fromTextArray(
            context: context,
            headers: [
              'Produto',
              'Pacotes Retirados',
              'Unid./Pacote',
              'Total Unidades',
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
              3: pw.Alignment.centerRight,
            },
            columnWidths: {
              0: const pw.FlexColumnWidth(4),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(2),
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
          _construirTotais(totalPacotes, totalUnidades),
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
    String? periodoFormatado,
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
                  periodoFormatado == null
                      ? 'RELATÓRIO MENSAL DE RETIRADAS'
                      : 'RELATÓRIO DIÁRIO DE RETIRADAS',
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                    color: _verdePoty,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  periodoFormatado == null
                      ? 'Referência: $anoMesFormatado'
                      : 'Período: $periodoFormatado',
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

  pw.Widget _construirTotais(int totalPacotes, int totalUnidades) {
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
            'Total de pacotes retirados:',
            NumeroFormatter.quantidade(totalPacotes),
          ),
          pw.SizedBox(height: 4),
          _linhaTotal(
            'Total de unidades retiradas:',
            NumeroFormatter.quantidade(totalUnidades),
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
