import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/data_provider.dart';
import '../models/client.dart';
import 'new_budget_screen.dart';
import 'budget_detail_screen.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final budgets = context.watch<DataProvider>().budgets;
    final clients = context.watch<DataProvider>().clients;

    return Scaffold(
      body: budgets.isEmpty
          ? const Center(child: Text('Nenhum orçamento gerado.'))
          : ListView.builder(
              itemCount: budgets.length,
              itemBuilder: (context, index) {
                final budget = budgets[index];
                final client = clients.firstWhere((c) => c.id == budget.clientId, orElse: () => Client(name: 'Desconhecido', phone: '', address: ''));
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.request_quote)),
                  title: Text('Orçamento #${budget.id}'),
                  subtitle: Text('Cliente: ${client.name}\nData: ${budget.createdAt}'),
                  isThreeLine: true,
                  trailing: Text('R\$ ${budget.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BudgetDetailScreen(budgetId: budget.id!),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_budget',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewBudgetScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
