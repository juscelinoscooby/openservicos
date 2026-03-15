import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../models/budget.dart';
import '../models/client.dart';
import '../models/checklist.dart';

class PdfGenerator {
  static Future<void> generateBudgetPdf(Budget budget, Client client) async {
    final pdf = pw.Document();
    
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                   pw.Text('ORÇAMENTO DE SERVIÇOS', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                   pw.Text('Nº ${budget.id}', style: pw.TextStyle(fontSize: 18, color: PdfColors.grey700)),
                ]
              ),
              pw.SizedBox(height: 20),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Dados do Cliente', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.Divider(),
                    pw.Text('Nome: ${client.name}'),
                    pw.Text('WhatsApp: ${client.phone}'),
                    pw.Text('Endereço: ${client.address}'),
                    pw.SizedBox(height: 8),
                    pw.Text('Data do Orçamento: ${budget.createdAt}'),
                  ],
                ),
              ),
              pw.SizedBox(height: 24),
              pw.Text('Descrição dos Serviços e Materiais', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              
              // Table Header
              pw.Container(
                 color: PdfColors.grey300,
                 padding: const pw.EdgeInsets.all(6),
                 child: pw.Row(
                   children: [
                     pw.Expanded(flex: 3, child: pw.Text('Item', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                     pw.Expanded(flex: 1, child: pw.Text('Qtd', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                     pw.Expanded(flex: 1, child: pw.Text('V. Unit', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                     pw.Expanded(flex: 1, child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right)),
                   ],
                 ),
              ),
              
              // Items
              ...budget.items.map((item) {
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200))
                  ),
                  child: pw.Row(
                     children: [
                       pw.Expanded(flex: 3, child: pw.Text(item.itemName ?? '')),
                       pw.Expanded(flex: 1, child: pw.Text('${item.quantity} ${item.itemUnit ?? ''}')),
                       pw.Expanded(flex: 1, child: pw.Text(currencyFormat.format(item.unitPrice))),
                       pw.Expanded(flex: 1, child: pw.Text(currencyFormat.format(item.quantity * item.unitPrice), textAlign: pw.TextAlign.right)),
                     ]
                  )
                );
              }),
              
              pw.SizedBox(height: 16),
              
              // Extra Fees and Total
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Taxas Extras: ${currencyFormat.format(budget.extraFees)}', style: const pw.TextStyle(fontSize: 14)),
                      pw.SizedBox(height: 4),
                      pw.Text('TOTAL GERAL: ${currencyFormat.format(budget.total)}', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                    ]
                  )
                ]
              ),
              
              pw.Spacer(),
              pw.Divider(),
              pw.Center(child: pw.Text('Orçamento válido por 15 dias.', style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic, color: PdfColors.grey600))),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Orcamento_${budget.id}_${client.name.replaceAll(' ', '_')}.pdf',
    );
  }

  static Future<void> generateReceiptPdf(Budget budget, Client client) async {
    final pdf = pw.Document();
    
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final today = DateFormat('dd/MM/yyyy').format(DateTime.now());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text('RECIBO DE PAGAMENTO', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 40),
              pw.Text('Nº do Orçamento/Serviço: ${budget.id}', style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
              pw.SizedBox(height: 20),
              
              pw.Paragraph(
                text: 'Recebi(emos) de ${client.name}, a importância de ${currencyFormat.format(budget.total)}, '
                'referente à prestação de serviços detalhados no orçamento nº ${budget.id}, realizado no endereço: '
                '${client.address}.',
                style: const pw.TextStyle(fontSize: 16, lineSpacing: 5),
              ),
              
              pw.SizedBox(height: 40),
              pw.Text('Para maior clareza firmamos o presente.', style: const pw.TextStyle(fontSize: 16)),
              
              pw.SizedBox(height: 80),
              
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Data: $today', style: const pw.TextStyle(fontSize: 16)),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Container(width: 200, height: 1, color: PdfColors.black),
                      pw.SizedBox(height: 4),
                      pw.Text('Assinatura do Prestador', style: const pw.TextStyle(fontSize: 14)),
                    ],
                  )
                ]
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Recibo_${budget.id}_${client.name.replaceAll(' ', '_')}.pdf',
    );
  }

  static Future<void> generateChecklistPdf(Checklist checklist, Client client) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                   pw.Text('CHECKLIST DE INSPEÇÃO', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                   pw.Text('Nº ${checklist.id}', style: pw.TextStyle(fontSize: 18, color: PdfColors.grey700)),
                ]
              ),
              pw.SizedBox(height: 20),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Dados do Cliente', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.Divider(),
                    pw.Text('Nome: ${client.name}'),
                    pw.Text('WhatsApp: ${client.phone}'),
                    pw.SizedBox(height: 8),
                    pw.Text('Equipamento: ${checklist.equipmentName}'),
                    pw.Text('Local: ${checklist.equipmentLocation}'),
                    pw.SizedBox(height: 8),
                    pw.Text('Data da Inspeção: ${checklist.createdAt}'),
                  ],
                ),
              ),
              pw.SizedBox(height: 24),
              pw.Text('Itens Verificados', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              if (checklist.items.isEmpty)
                pw.Text('Nenhum item adicionado.', style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
              ...checklist.items.map((item) {
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 0),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(item.description, style: pw.TextStyle(fontSize: 14)),
                      pw.Text(item.isOk ? 'OK' : 'NÃO OK', style: pw.TextStyle(fontSize: 14, color: item.isOk ? PdfColors.green700 : PdfColors.red700, fontWeight: pw.FontWeight.bold)),
                    ]
                  )
                );
              }),
              pw.SizedBox(height: 24),
              pw.Text('Laudo Técnico / Observações:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Container(
                 width: double.infinity,
                 padding: const pw.EdgeInsets.all(10),
                 decoration: pw.BoxDecoration(
                   color: PdfColors.grey200,
                   borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))
                 ),
                 child: pw.Text(checklist.observations),
              ),
              pw.Spacer(),
              pw.Divider(),
              pw.Center(child: pw.Text('Documento gerado automaticamente.', style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic, color: PdfColors.grey600))),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Checklist_${checklist.id}_${client.name.replaceAll(' ', '_')}.pdf',
    );
  }
}
