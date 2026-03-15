import 'package:flutter/material.dart';
import 'clients_tab.dart';
import 'services_tab.dart';
import 'materials_tab.dart';

class RegistrationsScreen extends StatelessWidget {
  const RegistrationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const Material(
            color: Color(0xFF1E88E5),
            child: TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              tabs: [
                Tab(text: 'Clientes'),
                Tab(text: 'Serviços'),
                Tab(text: 'Materiais'),
              ],
            ),
          ),
          Expanded(
            child: const TabBarView(
              children: [
                ClientsTab(),
                ServicesTab(),
                MaterialsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
