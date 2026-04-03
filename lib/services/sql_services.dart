import 'dart:developer';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:splitbill/models/bill_model.dart';
import 'package:splitbill/models/item_model.dart';

class SqlServices {
  static final SqlServices instance = SqlServices._init();
  static Database? _database;

  SqlServices._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('splitbill.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        participants TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        billId INTEGER NOT NULL,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        participants TEXT NOT NULL,
        firstPay TEXT NOT NULL,
        FOREIGN KEY (billId) REFERENCES bills (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- Bill CRUD ---

  Future<BillModel> insertBill(BillModel bill) async {
    final db = await instance.database;
    final id = await db.insert('bills', bill.toMap());
    bill.id = id;

    // Insert items if any
    for (var item in bill.items) {
      item.billId = id;
      await insertItem(item);
    }
    return bill;
  }

  Future<List<BillModel>> getBills() async {
    final db = await instance.database;
    final result = await db.query('bills');

    List<BillModel> bills = result
        .map((json) => BillModel.fromMap(json))
        .toList();

    // Fetch items for each bill
    for (var bill in bills) {
      if (bill.id != null) {
        bill.items = await getItemsForBill(bill.id!);
      }
    }
    return bills;
  }

  Future<int> updateBill(BillModel bill) async {
    final db = await instance.database;
    return await db.update(
      'bills',
      bill.toMap(),
      where: 'id = ?',
      whereArgs: [bill.id],
    );
  }

  Future<int> deleteBill(int id) async {
    final db = await instance.database;
    // Delete associated items first to maintain integrity since default PRAGMA foreign_keys is off in SQLite Android sometimes
    await db.delete('items', where: 'billId = ?', whereArgs: [id]);
    return await db.delete('bills', where: 'id = ?', whereArgs: [id]);
  }

  // --- Item CRUD ---

  Future<ItemModel> insertItem(ItemModel item) async {
    final db = await instance.database;
    final id = await db.insert('items', item.toMap());
    item.id = id;
    return item;
  }

  Future<List<ItemModel>> getItemsForBill(int billId) async {
    log("getting items");
    final db = await instance.database;
    final result = await db.query(
      'items',
      where: 'billId = ?',
      whereArgs: [billId],
    );
    return result.map((json) => ItemModel.fromMap(json)).toList();
  }

  Future<int> updateItem(ItemModel item) async {
    final db = await instance.database;
    return await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await instance.database;
    return await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
