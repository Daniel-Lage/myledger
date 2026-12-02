import 'package:myledger/models/contact_model.dart';
import 'package:myledger/models/payment_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

final initContactTable =
    '''CREATE TABLE ${ContactObject.tableName} (
        ${ContactObject.nameColumnName} TEXT PRIMARY KEY,
        ${ContactObject.balanceColumnName} INTEGER NOT NULL
      )''';

final initPaymentTable =
    '''CREATE TABLE ${PaymentObject.tableName} (
        ${PaymentObject.idColumnName} INTEGER PRIMARY KEY,
        ${PaymentObject.contactNameColumnName} TEXT,
        ${PaymentObject.valueColumnName} INTEGER,
        ${PaymentObject.typeColumnName} INTEGER,
        ${PaymentObject.createdAtColumnName} INTEGER NOT NULL,
        ${PaymentObject.descriptionColumnName} TEXT
      )''';

final dropContactTable = 'DROP TABLE IF EXISTS ${ContactObject.tableName}';
final dropPaymentTable = 'DROP TABLE IF EXISTS ${PaymentObject.tableName}';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'main.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => createTables(db),
      onUpgrade: (db, oldVersion, newVersion) => resetDatabase(db),
    );
  }

  Future<void> createTables(Database? db) async {
    db ??= await database;
    await db.execute(initContactTable);
    await db.execute(initPaymentTable);
  }

  Future<void> resetDatabase(Database? db) async {
    db ??= await database;
    await db.execute(dropContactTable);
    await db.execute(dropPaymentTable);
    await createTables(db);
  }
}
