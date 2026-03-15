import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/client.dart';
import '../models/service.dart';
import '../models/material.dart';
import '../models/budget.dart';
import '../models/checklist.dart';

class DatabaseHelper {
  static const _databaseName = "ServiceManager.db";
  static const _databaseVersion = 3; // Bumped version for equipment details

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT NOT NULL
      )
      ''');

    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        standard_value REAL NOT NULL
      )
      ''');

    await db.execute('''
      CREATE TABLE materials (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        unit TEXT NOT NULL,
        price REAL NOT NULL
      )
      ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL,
        extra_fees REAL NOT NULL,
        total REAL NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (client_id) REFERENCES clients (id)
      )
      ''');

    await db.execute('''
      CREATE TABLE budget_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        budget_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        item_id INTEGER NOT NULL,
        quantity REAL NOT NULL,
        unit_price REAL NOT NULL,
        FOREIGN KEY (budget_id) REFERENCES budgets (id)
      )
      ''');

    await _createChecklistTables(db);
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS checklists');
      await _createChecklistTables(db);
    } else if (oldVersion == 2) {
      // Upgrade from version 2 to 3: Add the new equipment columns to existing table
      await db.execute('ALTER TABLE checklists ADD COLUMN equipment_name TEXT DEFAULT ""');
      await db.execute('ALTER TABLE checklists ADD COLUMN equipment_location TEXT DEFAULT ""');
    }
  }

  Future _createChecklistTables(Database db) async {
    await db.execute('''
      CREATE TABLE checklists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL,
        equipment_name TEXT NOT NULL,
        equipment_location TEXT NOT NULL,
        observations TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (client_id) REFERENCES clients (id)
      )
      ''');

    await db.execute('''
      CREATE TABLE checklist_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        checklist_id INTEGER NOT NULL,
        description TEXT NOT NULL,
        is_ok INTEGER NOT NULL,
        FOREIGN KEY (checklist_id) REFERENCES checklists (id) ON DELETE CASCADE
      )
      ''');
  }

  // --- Client CRUD ---
  Future<int> insertClient(Client client) async {
    Database db = await instance.database;
    return await db.insert('clients', client.toMap());
  }

  Future<List<Client>> getClients() async {
    Database db = await instance.database;
    var res = await db.query('clients', orderBy: 'name ASC');
    return res.isNotEmpty ? res.map((c) => Client.fromMap(c)).toList() : [];
  }

  Future<int> updateClient(Client client) async {
    Database db = await instance.database;
    return await db.update('clients', client.toMap(), where: 'id = ?', whereArgs: [client.id]);
  }

  Future<int> deleteClient(int id) async {
    Database db = await instance.database;
    return await db.delete('clients', where: 'id = ?', whereArgs: [id]);
  }

  // --- Service CRUD ---
  Future<int> insertService(Service service) async {
    Database db = await instance.database;
    return await db.insert('services', service.toMap());
  }

  Future<List<Service>> getServices() async {
    Database db = await instance.database;
    var res = await db.query('services', orderBy: 'name ASC');
    return res.isNotEmpty ? res.map((s) => Service.fromMap(s)).toList() : [];
  }

  Future<int> updateService(Service service) async {
    Database db = await instance.database;
    return await db.update('services', service.toMap(), where: 'id = ?', whereArgs: [service.id]);
  }

  Future<int> deleteService(int id) async {
    Database db = await instance.database;
    return await db.delete('services', where: 'id = ?', whereArgs: [id]);
  }

  // --- Material CRUD ---
  Future<int> insertMaterial(ServiceMaterial material) async {
    Database db = await instance.database;
    return await db.insert('materials', material.toMap());
  }

  Future<List<ServiceMaterial>> getMaterials() async {
    Database db = await instance.database;
    var res = await db.query('materials', orderBy: 'name ASC');
    return res.isNotEmpty ? res.map((m) => ServiceMaterial.fromMap(m)).toList() : [];
  }

  Future<int> updateMaterial(ServiceMaterial material) async {
    Database db = await instance.database;
    return await db.update('materials', material.toMap(), where: 'id = ?', whereArgs: [material.id]);
  }

  Future<int> deleteMaterial(int id) async {
    Database db = await instance.database;
    return await db.delete('materials', where: 'id = ?', whereArgs: [id]);
  }

  // --- Budget CRUD ---
  Future<int> insertBudget(Budget budget, List<BudgetItem> items) async {
    Database db = await instance.database;
    int budgetId = 0;
    await db.transaction((txn) async {
      budgetId = await txn.insert('budgets', budget.toMap());
      for (var item in items) {
        item.budgetId = budgetId;
        await txn.insert('budget_items', item.toMap());
      }
    });
    return budgetId;
  }

  Future<List<Budget>> getBudgets() async {
    Database db = await instance.database;
    var res = await db.query('budgets', orderBy: 'created_at DESC');
    return res.isNotEmpty ? res.map((b) => Budget.fromMap(b)).toList() : [];
  }

  Future<Budget?> getBudgetWithItems(int budgetId) async {
    Database db = await instance.database;
    var budgetRes = await db.query('budgets', where: 'id = ?', whereArgs: [budgetId]);
    if (budgetRes.isEmpty) return null;

    Budget budget = Budget.fromMap(budgetRes.first);

    var itemsRes = await db.query('budget_items', where: 'budget_id = ?', whereArgs: [budgetId]);
    List<BudgetItem> items = [];
    
    for (var itemMap in itemsRes) {
      BudgetItem item = BudgetItem.fromMap(itemMap);
      if (item.type == 'service') {
        var sRes = await db.query('services', where: 'id = ?', whereArgs: [item.itemId]);
        if (sRes.isNotEmpty) {
          item.itemName = sRes.first['name'] as String;
          item.itemUnit = 'un';
        }
      } else if (item.type == 'material') {
        var mRes = await db.query('materials', where: 'id = ?', whereArgs: [item.itemId]);
        if (mRes.isNotEmpty) {
          item.itemName = mRes.first['name'] as String;
          item.itemUnit = mRes.first['unit'] as String;
        }
      }
      items.add(item);
    }
    budget.items = items;
    return budget;
  }

  Future<int> deleteBudget(int id) async {
    Database db = await instance.database;
    int count = 0;
    await db.transaction((txn) async {
      await txn.delete('budget_items', where: 'budget_id = ?', whereArgs: [id]);
      count = await txn.delete('budgets', where: 'id = ?', whereArgs: [id]);
    });
    return count;
  }

  // --- Checklist CRUD ---
  Future<int> insertChecklist(Checklist checklist) async {
    Database db = await instance.database;
    int checklistId = 0;
    await db.transaction((txn) async {
      checklistId = await txn.insert('checklists', checklist.toMap());
      for (var item in checklist.items) {
        item.checklistId = checklistId;
        await txn.insert('checklist_items', item.toMap());
      }
    });
    return checklistId;
  }

  Future<List<Checklist>> getChecklists() async {
    Database db = await instance.database;
    var res = await db.query('checklists', orderBy: 'created_at DESC');
    if (res.isEmpty) return [];

    List<Checklist> checklists = [];
    for (var cmap in res) {
      var checklist = Checklist.fromMap(cmap);
      var itemsRes = await db.query('checklist_items', where: 'checklist_id = ?', whereArgs: [checklist.id]);
      checklist.items = itemsRes.map((i) => ChecklistItem.fromMap(i)).toList();
      checklists.add(checklist);
    }
    return checklists;
  }

  Future<int> deleteChecklist(int id) async {
    Database db = await instance.database;
    int count = 0;
    await db.transaction((txn) async {
      await txn.delete('checklist_items', where: 'checklist_id = ?', whereArgs: [id]);
      count = await txn.delete('checklists', where: 'id = ?', whereArgs: [id]);
    });
    return count;
  }
}
