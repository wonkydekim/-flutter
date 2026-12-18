import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBProvider {
  DBProvider._();
  static final DBProvider db = DBProvider._();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    Directory dir = await getApplicationDocumentsDirectory();
    String path = '${dir.path}/weather.db';
    return await openDatabase(path, version: 2, onCreate: _createDB, onUpgrade: _upgradeDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''CREATE TABLE WeatherHistory(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      city TEXT, lat REAL, lng REAL, time TEXT, requested_at TEXT,
      air_temperature REAL, pressure REAL, humidity REAL, wind_speed REAL
    );''');
    await db.execute('''CREATE TABLE CalculationHistory(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      value REAL, input_unit TEXT, result REAL, output_unit TEXT, created_at TEXT
    );''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE WeatherHistory ADD COLUMN city TEXT');
    }
  }

  Future<void> addWeather(Map<String, dynamic> weather) async {
    Database db = await this.database;
    await db.insert('WeatherHistory', weather);
  }

  Future<List<Map<String, dynamic>>> getWeatherHistory() async {
    Database db = await this.database;
    return await db.query('WeatherHistory', orderBy: 'id DESC');
  }

  Future<int> deleteWeather(int id) async {
    Database db = await this.database;
    return await db.delete('WeatherHistory', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> addCalculation(Map<String, dynamic> calculation) async {
    Database db = await this.database;
    await db.insert('CalculationHistory', calculation);
  }

  Future<List<Map<String, dynamic>>> getCalculationHistory() async {
    Database db = await this.database;
    return await db.query('CalculationHistory', orderBy: 'id DESC');
  }

  Future<int> deleteCalculation(int id) async {
    Database db = await this.database;
    return await db.delete('CalculationHistory', where: 'id = ?', whereArgs: [id]);
  }

}
