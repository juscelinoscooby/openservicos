import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/material.dart';
import '../providers/data_provider.dart';

class MaterialsTab extends StatelessWidget {
  const MaterialsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final materials = context.watch<DataProvider>().materials;

    return Scaffold(
      body: materials.isEmpty
          ? const Center(child: Text('Nenhum material cadastrado.'))
          : ListView.builder(
              itemCount: materials.length,
              itemBuilder: (context, index) {
                final material = materials[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.inventory_2)),
                  title: Text(material.name),
                  subtitle: Text('R\$ ${material.price.toStringAsFixed(2)} / ${material.unit}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      context.read<DataProvider>().deleteMaterial(material.id!);
                    },
                  ),
                  onTap: () {
                    _showMaterialForm(context, material: material);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_material',
        onPressed: () => _showMaterialForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showMaterialForm(BuildContext context, {ServiceMaterial? material}) {
    showDialog(
      context: context,
      builder: (context) => MaterialFormDialog(material: material),
    );
  }
}

class MaterialFormDialog extends StatefulWidget {
  final ServiceMaterial? material;

  const MaterialFormDialog({super.key, this.material});

  @override
  State<MaterialFormDialog> createState() => _MaterialFormDialogState();
}

class _MaterialFormDialogState extends State<MaterialFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  String _selectedUnit = 'unidade';

  final List<String> _units = ['unidade', 'metro', 'kg', 'litro', 'caixa'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.material?.name ?? '');
    _priceController = TextEditingController(text: widget.material?.price.toString() ?? '');
    if (widget.material != null && _units.contains(widget.material!.unit)) {
      _selectedUnit = widget.material!.unit;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.material == null ? 'Novo Material/Peça' : 'Editar Material'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome do Material'),
              validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedUnit,
              decoration: const InputDecoration(labelText: 'Unidade de Medida'),
              items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
              onChanged: (v) {
                setState(() {
                  _selectedUnit = v!;
                });
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Preço (R\$)'),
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
              final newMaterial = ServiceMaterial(
                id: widget.material?.id,
                name: _nameController.text,
                unit: _selectedUnit,
                price: double.parse(_priceController.text.replaceAll(',', '.')),
              );
              if (widget.material == null) {
                context.read<DataProvider>().addMaterial(newMaterial);
              } else {
                context.read<DataProvider>().updateMaterial(newMaterial);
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
