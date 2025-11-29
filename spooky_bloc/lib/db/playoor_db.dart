import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/audio_item.dart';
import 'initial_audio_items.dart';

class PlayoorDatabase {
  static final PlayoorDatabase _instance = PlayoorDatabase._internal();
  factory PlayoorDatabase() => _instance;
  PlayoorDatabase._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'playoor.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE audioitem(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        assetPath TEXT NOT NULL,
        title TEXT NOT NULL,
        artist TEXT NOT NULL,
        imagePath TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertAudioItem(AudioItem item) async {
    final db = await database;
    return await db.insert(
      'audioitem',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<AudioItem>> getAllAudioItems() async {
    final db = await database;
    final result = await db.query('audioitem');
    return result.map((e) => AudioItem.fromMap(e)).toList();
  }

  Future<int> getAudioItemCount() async {
    final db = await database;
    final res = await db.rawQuery('SELECT COUNT(*) as count FROM audioitem');
    return Sqflite.firstIntValue(res) ?? 0;
  }
}

extension PlayoorSeed on PlayoorDatabase {
  Future<void> seedIfEmpty() async {
    final count = await getAudioItemCount();
    if (count > 0) return;

    for (final item in initialAudioItems) {
      await insertAudioItem(item);
    }
  }
}
