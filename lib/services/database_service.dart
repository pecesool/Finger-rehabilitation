import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/finger_data.dart';

class DatabaseService {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'finger_rehab.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            hand TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE readings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            session_id INTEGER NOT NULL,
            finger_name TEXT NOT NULL,
            value REAL NOT NULL,
            max_value REAL NOT NULL,
            FOREIGN KEY (session_id) REFERENCES sessions (id)
          )
        ''');
      },
    );
  }

  Future<int> saveSession(Session session) async {
    final db = await database;
    final sessionId = await db.insert('sessions', session.toMap());

    for (final reading in session.readings) {
      await db.insert('readings', reading.toMap(sessionId));
    }

    return sessionId;
  }

  Future<List<Session>> getAllSessions() async {
    final db = await database;
    final sessionsData = await db.query('sessions', orderBy: 'date DESC');

    final List<Session> sessions = [];
    for (final sessionMap in sessionsData) {
      final readingsData = await db.query(
        'readings',
        where: 'session_id = ?',
        whereArgs: [sessionMap['id']],
      );

      final readings = readingsData.map((r) => FingerReading(
        fingerName: r['finger_name'] as String,
        value: r['value'] as double,
        maxValue: r['max_value'] as double,
      )).toList();

      sessions.add(Session(
        id: sessionMap['id'] as int,
        date: DateTime.parse(sessionMap['date'] as String),
        hand: sessionMap['hand'] as String,
        readings: readings,
      ));
    }

    return sessions;
  }

  Future<void> deleteSession(int id) async {
    final db = await database;
    await db.delete('readings', where: 'session_id = ?', whereArgs: [id]);
    await db.delete('sessions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _db = null;
  }
}
