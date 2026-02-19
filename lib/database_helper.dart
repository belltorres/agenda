import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'contactos_quito.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE contactos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT, telefono TEXT, email TEXT, empresa TEXT
          )
        ''');
        
        // Inserción de los 10 registros ficticios de Quito
        List<Map<String, String>> empresas = [
          {'nombre': 'Juan Pérez', 'telefono': '0987654321', 'email': 'jperez@pichincha.com', 'empresa': 'Banco Pichincha'},
          {'nombre': 'María Cueva', 'telefono': '0912345678', 'email': 'mcueva@favorita.com', 'empresa': 'Supermaxi'},
          {'nombre': 'Carlos Mantilla', 'telefono': '0955566677', 'email': 'cmantilla@elcomercio.com', 'empresa': 'El Comercio'},
          {'nombre': 'Ana Belén', 'telefono': '0999888777', 'email': 'abelen@cnt.gob.ec', 'empresa': 'CNT EP'},
          {'nombre': 'Roberto Gomez', 'telefono': '0922334455', 'email': 'rgomez@udla.edu.ec', 'empresa': 'UDLA'},
          {'nombre': 'Lucía Torres', 'telefono': '0977665544', 'email': 'ltorres@marathon.com.ec', 'empresa': 'Marathon Sports'},
          {'nombre': 'Diego Rivas', 'telefono': '0944332211', 'email': 'drivas@tventas.com', 'empresa': 'TVentas'},
          {'nombre': 'Elena Vaca', 'telefono': '0966778899', 'email': 'evaca@movistar.com.ec', 'empresa': 'Movistar'},
          {'nombre': 'Pedro Ortiz', 'telefono': '0933221100', 'email': 'portiz@fybeca.com', 'empresa': 'Fybeca'},
          {'nombre': 'Sofía Reinoso', 'telefono': '0988001122', 'email': 'sreinoso@quito.gob.ec', 'empresa': 'Municipio de Quito'},
        ];

        for (var contacto in empresas) {
          await db.insert('contactos', contacto);
        }
      },
    );
  }

  // Funciones CRUD
  Future<List<Map<String, dynamic>>> getContactos(String query) async {
    final db = await database;
    if (query.isEmpty) {
      return await db.query('contactos');
    } else {
      return await db.query('contactos', where: 'nombre LIKE ?', whereArgs: ['%$query%']);
    }
  }

  Future<int> insert(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert('contactos', row);
  }

  Future<int> update(Map<String, dynamic> row) async {
    final db = await database;
    return await db.update('contactos', row, where: 'id = ?', whereArgs: [row['id']]);
  }

  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete('contactos', where: 'id = ?', whereArgs: [id]);
  }
}