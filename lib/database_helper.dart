import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Handles the SQLite database: creating the tables, seeding the 20 menu
/// items on first install, and all add/get/update/delete operations.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;
  DatabaseHelper._();

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'slice_co.db');
    return openDatabase(path, version: 1, onCreate: _create);
  }

  /// Runs once on first install: create tables and seed the menu.
  Future<void> _create(Database db, int version) async {
    await db.execute(
      'CREATE TABLE foods(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, cost REAL)',
    );
    await db.execute(
      'CREATE TABLE plans(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT, target REAL, total REAL, items TEXT)',
    );

    final menu = [
      ['Margherita Pizza', 12.99], ['Pepperoni Pizza', 14.49],
      ['Hawaiian Pizza', 14.99], ['Veggie Supreme Pizza', 15.49],
      ['Meat Lovers Pizza', 16.99], ['BBQ Chicken Pizza', 16.49],
      ['Four Cheese Pizza', 15.99], ['Buffalo Chicken Pizza', 16.49],
      ['Mushroom Pizza', 14.49], ['Deluxe Pizza', 17.49],
      ['Garlic Bread', 5.49], ['Cheesy Bread', 6.99],
      ['Chicken Wings', 9.99], ['Mozzarella Sticks', 7.49],
      ['Caesar Salad', 6.49], ['Fries', 4.99],
      ['Soft Drink', 1.99], ['Bottled Water', 1.49],
      ['Iced Tea', 2.49], ['Lemonade', 2.99],
    ];
    for (final item in menu) {
      await db.insert('foods', {'name': item[0], 'cost': item[1]});
    }
  }

  // ----- Food items -----
  Future<List<Map<String, dynamic>>> getFoods() async {
    final db = await database;
    return db.query('foods', orderBy: 'name');
  }

  Future<void> addFood(String name, double cost) async {
    final db = await database;
    await db.insert('foods', {'name': name, 'cost': cost});
  }

  Future<void> updateFood(int id, String name, double cost) async {
    final db = await database;
    await db.update('foods', {'name': name, 'cost': cost},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteFood(int id) async {
    final db = await database;
    await db.delete('foods', where: 'id = ?', whereArgs: [id]);
  }

  // ----- Order plans -----
  Future<void> addPlan(
      String date, double target, double total, String items) async {
    final db = await database;
    await db.insert('plans',
        {'date': date, 'target': target, 'total': total, 'items': items});
  }

  Future<List<Map<String, dynamic>>> getPlansByDate(String date) async {
    final db = await database;
    return db.query('plans',
        where: 'date = ?', whereArgs: [date], orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getAllPlans() async {
    final db = await database;
    return db.query('plans', orderBy: 'date DESC, id DESC');
  }

  Future<void> updatePlan(
      int id, String date, double target, double total, String items) async {
    final db = await database;
    await db.update(
        'plans', {'date': date, 'target': target, 'total': total, 'items': items},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deletePlan(int id) async {
    final db = await database;
    await db.delete('plans', where: 'id = ?', whereArgs: [id]);
  }
}