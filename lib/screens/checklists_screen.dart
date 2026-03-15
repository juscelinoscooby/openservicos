import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/checklist.dart';
import '../models/client.dart';
import '../providers/data_provider.dart';
import '../utils/pdf_generator.dart';
import '../utils/whatsapp_helper.dart';

class ChecklistsScreen extends StatelessWidget {
  const ChecklistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final checklists = context.watch<DataProvider>().checklists;

    return Scaffold(
      body: checklists.isEmpty
          ? const Center(child: Text('Nenhum checklist registrado.'))
          : ListView.builder(
              itemCount: checklists.length,
              itemBuilder: (context, index) {
                final checklist = checklists[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.fact_check)),
                  title: Text('Checklist #${checklist.id}'),
                  subtitle: Text('Data: ${checklist.createdAt}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      context.read<DataProvider>().deleteChecklist(checklist.id!);
                    },
                  ),
                  onTap: () {
                    _showChecklistDetails(context, checklist);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_checklist',
        onPressed: () => _navigateToNewChecklist(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _navigateToNewChecklist(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NewChecklistScreen()),
    );
  }

  void _showChecklistDetails(BuildContext context, Checklist checklist) {
    final client = context.read<DataProvider>().clients.firstWhere((c) => c.id == checklist.clientId, orElse: () => Client(name: 'Desconhecido', phone: '', address: ''));
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Checklist #${checklist.id}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Cliente: ${client.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Equipamento: ${checklist.equipmentName}'),
              Text('Local: ${checklist.equipmentLocation}'),
              const SizedBox(height: 12),
              const Text('Itens Verificados:', style: TextStyle(fontWeight: FontWeight.bold)),
              if (checklist.items.isEmpty)
                 const Text('Nenhum item adicionado.', style: TextStyle(fontStyle: FontStyle.italic)),
              ...checklist.items.map((item) => _buildStatusRow(item.description, item.isOk)),
              const Divider(),
              const Text('Laudo Técnico / Observações:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(checklist.observations),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              PdfGenerator.generateChecklistPdf(checklist, client);
            },
            child: const Text('Exportar PDF'),
          ),
          TextButton(
             onPressed: () {
               Navigator.pop(context);
               WhatsappHelper.sendChecklist(checklist, client);
             },
             child: const Text('WhatsApp', style: TextStyle(color: Colors.green)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, bool isOk) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            isOk ? 'OK' : 'NOK',
            style: TextStyle(
              color: isOk ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          )
        ],
      ),
    );
  }
}

class NewChecklistScreen extends StatefulWidget {
  const NewChecklistScreen({super.key});

  @override
  State<NewChecklistScreen> createState() => _NewChecklistScreenState();
}

class _NewChecklistScreenState extends State<NewChecklistScreen> {
  Client? _selectedClient;
  final List<ChecklistItem> _items = [];
  final _itemController = TextEditingController();
  final _equipmentNameController = TextEditingController();
  final _equipmentLocationController = TextEditingController();
  final _observationsController = TextEditingController();

  @override
  void dispose() {
    _itemController.dispose();
    _equipmentNameController.dispose();
    _equipmentLocationController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  void _addItem() {
    if (_itemController.text.trim().isEmpty) return;
    setState(() {
      _items.add(ChecklistItem(
        checklistId: 0, 
        description: _itemController.text.trim(), 
        isOk: true
      ));
      _itemController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final clients = context.read<DataProvider>().clients;

    return Scaffold(
      appBar: AppBar(title: const Text('Novo Checklist')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<Client>(
              decoration: const InputDecoration(labelText: 'Selecione o Cliente', filled: true),
              items: clients.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
              onChanged: (v) {
                setState(() {
                  _selectedClient = v;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _equipmentNameController,
              decoration: const InputDecoration(labelText: 'Equipamento (ex: Ar Split 12k)', filled: true),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _equipmentLocationController,
              decoration: const InputDecoration(labelText: 'Localização (ex: Sala de Reunião)', filled: true),
            ),
            const SizedBox(height: 24),
            const Text('Itens Inspecionados / Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _itemController,
                    decoration: const InputDecoration(labelText: 'Nome do Item (ex: Tensão)'),
                    onSubmitted: (_) => _addItem(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Color(0xFF1E88E5), size: 36),
                  onPressed: _addItem,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_items.isEmpty)
               const Text('Adicione itens acima para inspecioná-los.', style: TextStyle(fontStyle: FontStyle.italic)),
            ..._items.asMap().entries.map((entry) {
              int index = entry.key;
              ChecklistItem item = entry.value;
              return Card(
                child: SwitchListTile(
                  title: Text(item.description),
                  subtitle: Text(item.isOk ? 'Status: OK' : 'Status: NOK', style: TextStyle(color: item.isOk ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                  value: item.isOk,
                  onChanged: (v) {
                    setState(() {
                      _items[index].isOk = v;
                    });
                  },
                  secondary: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.grey),
                    onPressed: () {
                       setState(() {
                         _items.removeAt(index);
                       });
                    },
                  ),
                ),
              );
            }),
            
            const SizedBox(height: 24),
            TextField(
              controller: _observationsController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Laudo Técnico / Observações',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_selectedClient == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione um cliente')));
                    return;
                  }
                  if (_equipmentNameController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe o equipamento')));
                    return;
                  }
                  final newChecklist = Checklist(
                    clientId: _selectedClient!.id!,
                    equipmentName: _equipmentNameController.text.trim(),
                    equipmentLocation: _equipmentLocationController.text.trim(),
                    observations: _observationsController.text,
                    createdAt: DateTime.now().toIso8601String().substring(0, 16).replaceAll('T', ' '),
                    items: _items,
                  );
                  context.read<DataProvider>().addChecklist(newChecklist);
                  Navigator.pop(context);
                },
                child: const Text('Salvar Relatório'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
