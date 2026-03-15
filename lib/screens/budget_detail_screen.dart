import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/budget.dart';
import '../models/client.dart';
import '../providers/data_provider.dart';
import '../utils/pdf_generator.dart'; // We'll create this next
import '../utils/whatsapp_helper.dart'; // We'll create this next

class BudgetDetailScreen extends StatelessWidget {
  final int budgetId;

  const BudgetDetailScreen({super.key, required this.budgetId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Orçamento'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              context.read<DataProvider>().deleteBudget(budgetId);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: FutureBuilder<Budget?>(
        future: context.read<DataProvider>().getBudgetDetails(budgetId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Orçamento não encontrado.'));
          }

          final budget = snapshot.data!;
          final client = context.read<DataProvider>().clients.firstWhere(
            (c) => c.id == budget.clientId, 
            orElse: () => Client(name: 'Desconhecido', phone: '', address: '')
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCard(budget, client),
                const SizedBox(height: 16),
                const Text('Itens do Orçamento', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...budget.items.map((item) => _buildItemRow(item)),
                const Divider(),
                _buildSummaryRow('Taxas Extras:', budget.extraFees),
                _buildSummaryRow('TOTAL:', budget.total, isTotal: true),
                const SizedBox(height: 32),
                
                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Exportar PDF'),
                    onPressed: () => PdfGenerator.generateBudgetPdf(budget, client),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    icon: const Icon(Icons.chat, color: Colors.white),
                    label: const Text('Enviar via WhatsApp', style: TextStyle(color: Colors.white)),
                    onPressed: () => WhatsappHelper.sendBudget(budget, client),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.receipt_long),
                    label: const Text('Gerar Recibo de Pagamento'),
                    onPressed: () => PdfGenerator.generateReceiptPdf(budget, client),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(Budget budget, Client client) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Orçamento #${budget.id}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Data: ${budget.createdAt}'),
            const Divider(),
            Text('Cliente: ${client.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Telefone: ${client.phone}'),
            Text('Endereço: ${client.address}'),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(BudgetItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text('${item.quantity}x ${item.itemName}')),
          Text('R\$ ${(item.quantity * item.unitPrice).toStringAsFixed(2)}'),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, fontSize: isTotal ? 18 : 14)),
          Text('R\$ ${value.toStringAsFixed(2)}', style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, fontSize: isTotal ? 18 : 14)),
        ],
      ),
    );
  }
}
