import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/client.dart';
import '../models/service.dart';
import '../models/material.dart';
import '../models/budget.dart';
import '../providers/data_provider.dart';
import 'clients_tab.dart'; // To reuse ClientFormDialog
import 'services_tab.dart'; // To reuse ServiceFormDialog
import 'materials_tab.dart'; // To reuse MaterialFormDialog

class NewBudgetScreen extends StatefulWidget {
  const NewBudgetScreen({super.key});

  @override
  State<NewBudgetScreen> createState() => _NewBudgetScreenState();
}

class _NewBudgetScreenState extends State<NewBudgetScreen> {
  Client? _selectedClient;
  final List<BudgetItem> _items = [];
  final _extraFeesController = TextEditingController(text: '0.00');

  @override
  void dispose() {
    _extraFeesController.dispose();
    super.dispose();
  }

  double get _total {
    double sum = _items.fold(0.0, (prev, item) => prev + (item.quantity * item.unitPrice));
    double extra = double.tryParse(_extraFeesController.text.replaceAll(',', '.')) ?? 0.0;
    return sum + extra;
  }

  @override
  Widget build(BuildContext context) {
    final clients = context.watch<DataProvider>().clients;

    return Scaffold(
      appBar: AppBar(title: const Text('Novo Orçamento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Client Selection Row
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<Client>(
                    decoration: const InputDecoration(labelText: 'Selecione o Cliente', filled: true),
                    value: _selectedClient,
                    items: clients.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedClient = v;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.person_add, color: Color(0xFF1E88E5)),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => const ClientFormDialog(),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Items List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                 const Text('Serviços e Materiais', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                 Row(
                   children: [
                     TextButton.icon(
                       icon: const Icon(Icons.add_task),
                       label: const Text('Serviço'),
                       onPressed: () => _addServiceDialog(),
                     ),
                     TextButton.icon(
                       icon: const Icon(Icons.add_shopping_cart),
                       label: const Text('Material'),
                       onPressed: () => _addMaterialDialog(),
                     ),
                   ],
                 ),
              ],
            ),
            const Divider(),
            if (_items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text('Nenhum item adicionado.', textAlign: TextAlign.center),
              ),
            ..._items.asMap().entries.map((entry) {
              int index = entry.key;
              BudgetItem item = entry.value;
              return ListTile(
                title: Text(item.itemName ?? 'Item'),
                subtitle: Text('${item.quantity} ${item.itemUnit ?? ''} x R\$ ${item.unitPrice.toStringAsFixed(2)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('R\$ ${(item.quantity * item.unitPrice).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.remove_circle, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _items.removeAt(index);
                        });
                      },
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),
            // Extra Fees
            TextFormField(
              controller: _extraFeesController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Taxas Extras (Deslocamento, etc) - R\$'),
              onChanged: (v) {
                setState(() {}); // Trigger rebuild to update total
              },
            ),
            
            const SizedBox(height: 32),
            // Totalizer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total do Orçamento', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('R\$ ${_total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                if (_selectedClient == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione um cliente')));
                    return;
                }
                if (_items.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adicione pelo menos um serviço ou material')));
                    return;
                }
                final budget = Budget(
                  clientId: _selectedClient!.id!,
                  extraFees: double.tryParse(_extraFeesController.text.replaceAll(',', '.')) ?? 0.0,
                  total: _total,
                  createdAt: DateTime.now().toIso8601String().substring(0, 16).replaceAll('T', ' '),
                );
                context.read<DataProvider>().addBudget(budget, _items);
                Navigator.pop(context);
              },
              child: const Text('Salvar Orçamento', style: TextStyle(fontSize: 18)),
            )

          ],
        ),
      ),
    );
  }

  void _addServiceDialog() {
    Service? selectedService;
    final quantityController = TextEditingController(text: '1');
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateBuilder) {
            return AlertDialog(
              title: const Text('Adicionar Serviço'),
              content: Consumer<DataProvider>(
                builder: (context, data, child) {
                  final services = data.services;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<Service>(
                              decoration: const InputDecoration(labelText: 'Selecionar Serviço'),
                              items: services.map((s) => DropdownMenuItem(value: s, child: Text(s.name))).toList(),
                              onChanged: (v) {
                                setStateBuilder(() {
                                  selectedService = v;
                                  priceController.text = v!.standardValue.toStringAsFixed(2);
                                });
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: Colors.blue),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => const ServiceFormDialog(),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: quantityController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Qtd'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: priceController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(labelText: 'Preço (R\$)'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selectedService != null) {
                      setState(() {
                         _items.add(BudgetItem(
                           budgetId: 0, // Assigned later
                           type: 'service',
                           itemId: selectedService!.id!,
                           quantity: double.tryParse(quantityController.text) ?? 1.0,
                           unitPrice: double.tryParse(priceController.text.replaceAll(',', '.')) ?? 0.0,
                           itemName: selectedService!.name,
                           itemUnit: 'un',
                         ));
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Adicionar'),
                ),
              ],
            );
          }
        );
      }
    );
  }

  void _addMaterialDialog() {
    ServiceMaterial? selectedMaterial;
    final quantityController = TextEditingController(text: '1');
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateBuilder) {
            return AlertDialog(
              title: const Text('Adicionar Material'),
              content: Consumer<DataProvider>(
                builder: (context, data, child) {
                  final materials = data.materials;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<ServiceMaterial>(
                              decoration: const InputDecoration(labelText: 'Selecionar Material'),
                              items: materials.map((m) => DropdownMenuItem(value: m, child: Text(m.name))).toList(),
                              onChanged: (v) {
                                setStateBuilder(() {
                                  selectedMaterial = v;
                                  priceController.text = v!.price.toStringAsFixed(2);
                                });
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: Colors.blue),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => const MaterialFormDialog(),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: quantityController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Qtd'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: priceController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(labelText: 'Preço (R\$)'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selectedMaterial != null) {
                      setState(() {
                         _items.add(BudgetItem(
                           budgetId: 0,
                           type: 'material',
                           itemId: selectedMaterial!.id!,
                           quantity: double.tryParse(quantityController.text) ?? 1.0,
                           unitPrice: double.tryParse(priceController.text.replaceAll(',', '.')) ?? 0.0,
                           itemName: selectedMaterial!.name,
                           itemUnit: selectedMaterial!.unit,
                         ));
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Adicionar'),
                ),
              ],
            );
          }
        );
      }
    );
  }
}
