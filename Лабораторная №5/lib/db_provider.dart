import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBProvider {
  DBProvider._();

  static final DBProvider db = DBProvider._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    Directory dir = await getApplicationDocumentsDirectory();
    String path = '${dir.path}/mybase.db';
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''CREATE TABLE Calculation(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      a REAL,
      b REAL,
      agreement INTEGER,
      result REAL
    );''');
  }

  Future<void> addCalculation(Map<String, dynamic> calculation) async {
    Database db = await this.database;
    await db.insert('Calculation', calculation);
  }

  Future<List<Map<String, dynamic>>> getAllCalculation() async {
    Database db = await this.database;
    final List<Map<String, dynamic>> data = await db.query('Calculation');
    return data;
  }

  Future<List<Map<String, dynamic>>> getCalculation(int id) async {
    Database db = await this.database;
    final List<Map<String, dynamic>> data =
        await db.query('Calculation', where: 'id = ?', whereArgs: [id]);
    return data;
  }

  Future<int> deleteCalculation(int id) async {
    Database db = await this.database;
    return await db.delete('Calculation', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateCalculation(
      Map<String, dynamic> calculation, int id) async {
    Database db = await this.database;
    return await db.update('Calculation', calculation,
        where: 'id = ?', whereArgs: [id]);
  }
}
