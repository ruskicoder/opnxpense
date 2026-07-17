import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/project_models.dart';

class SQLiteService {
  static final SQLiteService _instance = SQLiteService._internal();
  factory SQLiteService() => _instance;
  SQLiteService._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'smartcart.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onOpen: (db) async {
        await db.execute('CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE projects (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        projectId TEXT NOT NULL,
        data TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE items (
        id TEXT PRIMARY KEY,
        orderId TEXT NOT NULL,
        data TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE payments (
        id TEXT PRIMARY KEY,
        orderId TEXT NOT NULL,
        data TEXT NOT NULL
      )
    ''');
  }

  // --- PROJECTS ---
  Future<List<Project>> getProjects() async {
    final db = await database;
    final maps = await db.query('projects');
    return maps.map((e) => Project.fromJson(jsonDecode(e['data'] as String))).toList();
  }

  Future<void> saveProject(Project project) async {
    final db = await database;
    await db.insert(
      'projects',
      {
        'id': project.id,
        'data': jsonEncode(project.toJson()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteProject(String projectId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('projects', where: 'id = ?', whereArgs: [projectId]);
      
      // Cascade delete orders, items, and payments
      final orders = await txn.query('orders', where: 'projectId = ?', whereArgs: [projectId]);
      for (var o in orders) {
        final orderId = o['id'] as String;
        await txn.delete('items', where: 'orderId = ?', whereArgs: [orderId]);
        await txn.delete('payments', where: 'orderId = ?', whereArgs: [orderId]);
      }
      await txn.delete('orders', where: 'projectId = ?', whereArgs: [projectId]);
    });
  }

  // --- ORDERS ---
  Future<List<Order>> getOrders(String projectId) async {
    final db = await database;
    final maps = await db.query('orders', where: 'projectId = ?', whereArgs: [projectId]);
    return maps.map((e) => Order.fromJson(jsonDecode(e['data'] as String))).toList();
  }

  Future<void> saveOrder(Order order) async {
    final db = await database;
    await db.insert(
      'orders',
      {
        'id': order.id,
        'projectId': order.projectId,
        'data': jsonEncode(order.toJson()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteOrder(String orderId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('orders', where: 'id = ?', whereArgs: [orderId]);
      await txn.delete('items', where: 'orderId = ?', whereArgs: [orderId]);
      await txn.delete('payments', where: 'orderId = ?', whereArgs: [orderId]);
    });
  }

  // --- ITEMS ---
  Future<List<OrderItem>> getItems(String orderId) async {
    final db = await database;
    final maps = await db.query('items', where: 'orderId = ?', whereArgs: [orderId]);
    return maps.map((e) => OrderItem.fromJson(jsonDecode(e['data'] as String))).toList();
  }

  Future<void> saveItem(OrderItem item) async {
    final db = await database;
    await db.insert(
      'items',
      {
        'id': item.id,
        'orderId': item.orderId,
        'data': jsonEncode(item.toJson()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteItem(String itemId) async {
    final db = await database;
    await db.delete('items', where: 'id = ?', whereArgs: [itemId]);
  }

  // --- PAYMENTS ---
  Future<List<Payment>> getPayments(String orderId) async {
    final db = await database;
    final maps = await db.query('payments', where: 'orderId = ?', whereArgs: [orderId]);
    return maps.map((e) => Payment.fromJson(jsonDecode(e['data'] as String))).toList();
  }

  Future<void> savePayment(Payment payment) async {
    final db = await database;
    await db.insert(
      'payments',
      {
        'id': payment.id,
        'orderId': payment.orderId,
        'data': jsonEncode(payment.toJson()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deletePayment(String id) async {
    final db = await database;
    await db.delete('payments', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('projects');
    await db.delete('orders');
    await db.delete('items');
    await db.delete('payments');
  }

  Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (maps.isEmpty) return null;
    return maps.first['value'] as String?;
  }
}
