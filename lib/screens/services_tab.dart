import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/service.dart';
import '../providers/data_provider.dart';

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.watch<DataProvider>().services;

    return Scaffold(
      body: services.isEmpty
          ? const Center(child: Text('Nenhum serviço cadastrado.'))
          : ListView.builder(
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.build)),
                  title: Text(service.name),
                  subtitle: Text('Valor padrão: R\$ ${service.standardValue.toStringAsFixed(2)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      context.read<DataProvider>().deleteService(service.id!);
                    },
                  ),
                  onTap: () {
                    _showServiceForm(context, service: service);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_service',
        onPressed: () => _showServiceForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showServiceForm(BuildContext context, {Service? service}) {
    showDialog(
      context: context,
      builder: (context) => ServiceFormDialog(service: service),
    );
  }
}

class ServiceFormDialog extends StatefulWidget {
  final Service? service;

  const ServiceFormDialog({super.key, this.service});

  @override
  State<ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<ServiceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _valueController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.service?.name ?? '');
    _valueController = TextEditingController(text: widget.service?.standardValue.toString() ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.service == null ? 'Novo Serviço' : 'Editar Serviço'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome do Serviço'),
              validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _valueController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Valor Padrão (R\$)'),
              validator: (v) {
                if (v!.isEmpty) return 'Campo obrigatório';
                if (double.tryParse(v.replaceAll(',', '.')) == null) return 'Valor inválido';
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newService = Service(
                id: widget.service?.id,
                name: _nameController.text,
                standardValue: double.parse(_valueController.text.replaceAll(',', '.')),
              );
              if (widget.service == null) {
                context.read<DataProvider>().addService(newService);
              } else {
                context.read<DataProvider>().updateService(newService);
              }
              Navigator.pop(context);
            }
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
