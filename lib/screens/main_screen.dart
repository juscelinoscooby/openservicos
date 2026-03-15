import 'package:flutter/material.dart';
import 'budgets_screen.dart';
import 'registrations_screen.dart';
import 'checklists_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    BudgetsScreen(),
    RegistrationsScreen(),
    ChecklistsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestor de Serviços'),
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.request_quote),
            label: 'Orçamentos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: 'Cadastros',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check),
            label: 'Checklists',
          ),
        ],
      ),
    );
  }
}
