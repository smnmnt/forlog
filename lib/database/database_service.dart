import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    if (kIsWeb) {
      throw UnsupportedError('Локальная SQLite-база недоступна в Web-сборке');
    }

    if (Platform.isLinux || Platform.isWindows) {
      ffi.sqfliteFfiInit();
      databaseFactory = ffi.databaseFactoryFfi;
    }

    final databasesDirectory = await getDatabasesPath();
    _database = await openDatabase(
      path.join(databasesDirectory, 'orchidlog.db'),
      version: 3,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _create,
      onUpgrade: _upgrade,
    );
    return _database!;
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE flowers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dob TEXT,
        size TEXT,
        notes TEXT,
        archived INTEGER NOT NULL DEFAULT 0,
        archived_at TEXT,
        created_at TEXT,
        updated_at TEXT,
        image_name TEXT
      )
    ''');
    await _createFlowerImagesTable(db);
    await _importFlowers(db);
    await _importFlowerImages(db);
  }

  Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE flowers ADD COLUMN image_name TEXT');
    }
    if (oldVersion < 3) {
      await _createFlowerImagesTable(db);
    }
    await _importFlowerImages(db);
  }

  Future<void> _createFlowerImagesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS flower_images (
        id INTEGER PRIMARY KEY,
        flower_id INTEGER NOT NULL,
        image_name TEXT NOT NULL,
        is_main INTEGER NOT NULL DEFAULT 0,
        taken_at TEXT,
        created_at TEXT,
        updated_at TEXT,
        FOREIGN KEY (flower_id) REFERENCES flowers(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS flower_images_flower_id_index
      ON flower_images (flower_id)
    ''');
  }

  Future<void> _importFlowers(Database db) async {
    final dump = await rootBundle.loadString('assets/temp/orchidlog.sql');
    final rows = _readInsertRows(dump, 'flowers');
    final batch = db.batch();
    for (final row in rows) {
      if (row.length != 9) continue;
      batch.insert('flowers', {
        'id': int.tryParse(row[0] ?? ''),
        'name': row[1] ?? 'Без названия',
        'dob': row[2],
        'size': row[3],
        'notes': row[4],
        'archived': int.tryParse(row[5] ?? '0') ?? 0,
        'archived_at': row[6],
        'created_at': row[7],
        'updated_at': row[8],
      });
    }
    await batch.commit(noResult: true);
  }

  Future<void> _importFlowerImages(Database db) async {
    final dump = await rootBundle.loadString('assets/temp/orchidlog.sql');
    final rows = _readInsertRows(dump, 'flower_images');
    final flowerRows = await db.query('flowers', columns: ['id']);
    final flowerIds = flowerRows.map((row) => row['id'] as int).toSet();
    final images = <int, ({String name, bool isMain})>{};
    for (final row in rows) {
      if (row.length != 8) continue;
      final flowerId = int.tryParse(row[1] ?? '');
      final link = row[3];
      if (flowerId == null || !flowerIds.contains(flowerId) || link == null) {
        continue;
      }
      final imageName = link.split('/').last;
      final isMain = row[2] == '1';
      final existing = images[flowerId];
      if (existing == null || isMain && !existing.isMain) {
        images[flowerId] = (name: imageName, isMain: isMain);
      }
    }

    final batch = db.batch();
    for (final entry in images.entries) {
      batch.update(
        'flowers',
        {'image_name': entry.value.name},
        where: 'id = ?',
        whereArgs: [entry.key],
      );
    }
    for (final row in rows) {
      if (row.length != 8) continue;
      final id = int.tryParse(row[0] ?? '');
      final flowerId = int.tryParse(row[1] ?? '');
      final link = row[3];
      if (id == null ||
          flowerId == null ||
          !flowerIds.contains(flowerId) ||
          link == null) {
        continue;
      }
      batch.insert('flower_images', {
        'id': id,
        'flower_id': flowerId,
        'image_name': link.split('/').last,
        'is_main': int.tryParse(row[2] ?? '0') ?? 0,
        'taken_at': row[5],
        'created_at': row[6],
        'updated_at': row[7],
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  List<List<String?>> _readInsertRows(String dump, String table) {
    final marker = 'INSERT INTO `$table`';
    final rows = <List<String?>>[];
    var offset = 0;
    while (true) {
      final start = dump.indexOf(marker, offset);
      if (start < 0) break;
      final valuesStart = dump.indexOf('VALUES', start);
      final blockEnd = dump.indexOf('\n\n--', valuesStart);
      if (valuesStart < 0 || blockEnd < 0) break;
      final end = dump.lastIndexOf(';', blockEnd);
      if (end < valuesStart) break;
      rows.addAll(
        _SqlValuesParser(
          dump.substring(valuesStart + 'VALUES'.length, end),
        ).parse(),
      );
      offset = blockEnd;
    }
    return rows;
  }
}

class _SqlValuesParser {
  _SqlValuesParser(this.source);

  final String source;
  int _index = 0;

  List<List<String?>> parse() {
    final rows = <List<String?>>[];
    while (_index < source.length) {
      _skipUntilRow();
      if (_index >= source.length) break;
      _index++;
      rows.add(_readRow());
    }
    return rows;
  }

  void _skipUntilRow() {
    while (_index < source.length && source[_index] != '(') {
      _index++;
    }
  }

  List<String?> _readRow() {
    final values = <String?>[];
    while (_index < source.length) {
      _skipWhitespace();
      values.add(source[_index] == "'" ? _readString() : _readLiteral());
      _skipWhitespace();
      if (_index >= source.length || source[_index] == ')') {
        _index++;
        return values;
      }
      if (source[_index] == ',') _index++;
    }
    return values;
  }

  String _readString() {
    _index++;
    final result = StringBuffer();
    while (_index < source.length) {
      final character = source[_index++];
      if (character == "'") break;
      if (character == r'\' && _index < source.length) {
        final escaped = source[_index++];
        result.write(switch (escaped) {
          'n' => '\n',
          'r' => '\r',
          't' => '\t',
          _ => escaped,
        });
      } else {
        result.write(character);
      }
    }
    return result.toString();
  }

  String? _readLiteral() {
    final start = _index;
    while (_index < source.length &&
        source[_index] != ',' &&
        source[_index] != ')') {
      _index++;
    }
    final value = source.substring(start, _index).trim();
    return value.toUpperCase() == 'NULL' ? null : value;
  }

  void _skipWhitespace() {
    while (_index < source.length && source[_index].trim().isEmpty) {
      _index++;
    }
  }
}
