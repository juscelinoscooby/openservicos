import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../models/client.dart';
import '../providers/data_provider.dart';

class ClientsTab extends StatelessWidget {
  const ClientsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final clients = context.watch<DataProvider>().clients;

    return Scaffold(
      body: clients.isEmpty
          ? const Center(child: Text('Nenhum cliente cadastrado.'))
          : ListView.builder(
              itemCount: clients.length,
              itemBuilder: (context, index) {
                final client = clients[index];
                return ListTile(
                  leading: CircleAvatar(child: Text(client.name[0].toUpperCase())),
                  title: Text(client.name),
                  subtitle: Text('${client.phone}\n${client.address}'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      context.read<DataProvider>().deleteClient(client.id!);
                    },
                  ),
                  onTap: () {
                    _showClientForm(context, client: client);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_client',
        onPressed: () => _showClientForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showClientForm(BuildContext context, {Client? client}) {
    showDialog(
      context: context,
      builder: (context) => ClientFormDialog(client: client),
    );
  }
}

class ClientFormDialog extends StatefulWidget {
  final Client? client;

  const ClientFormDialog({super.key, this.client});

  @override
  State<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  final phoneMask = MaskTextInputFormatter(
    mask: '(##) #####-####', 
    filter: { "#": RegExp(r'[0-9]') },
    type: MaskAutoCompletionType.lazy,
  );

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.client?.name ?? '');
    _phoneController = TextEditingController(text: widget.client?.phone ?? '');
    _addressController = TextEditingController(text: widget.client?.address ?? '');
    if (widget.client != null) {
      phoneMask.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: widget.client!.phone));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.client == null ? 'Novo Cliente' : 'Editar Cliente'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome Completo'),
                validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                inputFormatters: [phoneMask],
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'WhatsApp'),
                validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Endereço Completo'),
                validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
              ),
            ],
          ),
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
              final newClient = Client(
                id: widget.client?.id,
                name: _nameController.text,
                phone: _phoneController.text,
                address: _addressController.text,
              );
              if (widget.client == null) {
                context.read<DataProvider>().addClient(newClient);
              } else {
                context.read<DataProvider>().updateClient(newClient);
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
