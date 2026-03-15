import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../models/client.dart';
import '../models/service.dart';
import '../models/material.dart';
import '../models/budget.dart';
import '../models/checklist.dart';

class DataProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Client> _clients = [];
  List<Service> _services = [];
  List<ServiceMaterial> _materials = [];
  List<Budget> _budgets = [];
  List<Checklist> _checklists = [];

  List<Client> get clients => _clients;
  List<Service> get services => _services;
  List<ServiceMaterial> get materials => _materials;
  List<Budget> get budgets => _budgets;
  List<Checklist> get checklists => _checklists;

  DataProvider() {
    loadAllData();
  }

  Future<void> loadAllData() async {
    await Future.wait([
      loadClients(),
      loadServices(),
      loadMaterials(),
      loadBudgets(),
      loadChecklists(),
    ]);
  }

  Future<void> loadClients() async {
    _clients = await _db.getClients();
    notifyListeners();
  }

  Future<void> addClient(Client client) async {
    await _db.insertClient(client);
    await loadClients();
  }

  Future<void> updateClient(Client client) async {
    await _db.updateClient(client);
    await loadClients();
  }

  Future<void> deleteClient(int id) async {
    await _db.deleteClient(id);
    await loadClients();
  }

  Future<void> loadServices() async {
    _services = await _db.getServices();
    notifyListeners();
  }

  Future<void> addService(Service service) async {
    await _db.insertService(service);
    await loadServices();
  }

  Future<void> updateService(Service service) async {
    await _db.updateService(service);
    await loadServices();
  }

  Future<void> deleteService(int id) async {
    await _db.deleteService(id);
    await loadServices();
  }

  Future<void> loadMaterials() async {
    _materials = await _db.getMaterials();
    notifyListeners();
  }

  Future<void> addMaterial(ServiceMaterial material) async {
    await _db.insertMaterial(material);
    await loadMaterials();
  }

  Future<void> updateMaterial(ServiceMaterial material) async {
    await _db.updateMaterial(material);
    await loadMaterials();
  }

  Future<void> deleteMaterial(int id) async {
    await _db.deleteMaterial(id);
    await loadMaterials();
  }

  Future<void> loadBudgets() async {
    _budgets = await _db.getBudgets();
    notifyListeners();
  }

  Future<void> addBudget(Budget budget, List<BudgetItem> items) async {
    await _db.insertBudget(budget, items);
    await loadBudgets();
  }

  Future<Budget?> getBudgetDetails(int id) async {
    return await _db.getBudgetWithItems(id);
  }

  Future<void> deleteBudget(int id) async {
    await _db.deleteBudget(id);
    await loadBudgets();
  }

  Future<void> loadChecklists() async {
    _checklists = await _db.getChecklists();
    notifyListeners();
  }

  Future<void> addChecklist(Checklist checklist) async {
    await _db.insertChecklist(checklist);
    await loadChecklists();
  }

  Future<void> deleteChecklist(int id) async {
    await _db.deleteChecklist(id);
    await loadChecklists();
  }
}
