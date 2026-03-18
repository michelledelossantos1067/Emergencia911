// Dianny Michelle De los Santos De los Santos
// Matricula: 2024-0213

import 'package:emergencias_911/models/evento.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService{
  static Database? _database;
  static const String _tableName = 'eventos';

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'emergencia.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            fecha TEXT NOT NULL,
            titulo TEXT NOT NULL,
            descripcion TEXT NOT NULL,
            fotoPath TEXT
          )
        ''');
      },
    );
  }
  static Future<void> insertarEvento(Evento evento) async {
    final db = await database;
    await db.insert(
      _tableName,
      evento.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  static Future<List<Evento>> obtenerEventos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'fecha DESC',
    );
    return List.generate(maps.length, (i) => Evento.fromMap(maps[i]));
  }
  static Future<Evento?> obtenerEventoPorId(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Evento.fromMap(maps.first);
  }
  static Future<void> eliminarEvento(String id) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  static Future<void> actualizarEvento(Evento evento) async {
    final db = await database;
    await db.update(
      _tableName,
      evento.toMap(),
      where: 'id = ?',
      whereArgs: [evento.id],
    );
}
}