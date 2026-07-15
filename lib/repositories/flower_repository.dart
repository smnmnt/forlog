import 'package:sqflite/sqflite.dart';

import '../database/database_service.dart';
import '../models/flower.dart';
import '../models/flower_photo.dart';
import '../models/flower_query.dart';

class FlowerRepository {
  FlowerRepository({DatabaseService? databaseService})
    : _databaseService = databaseService ?? DatabaseService.instance;

  final DatabaseService _databaseService;

  Future<List<Flower>> getAll({
    String search = '',
    FlowerSort sort = FlowerSort.nameAZ,
    FlowerFilter filter = FlowerFilter.active,
  }) async {
    final db = await _databaseService.database;
    final conditions = <String>[];
    final arguments = <Object?>[];
    final normalizedSearch = search.trim();

    if (normalizedSearch.isNotEmpty) {
      conditions.add(
        '(name LIKE ? ESCAPE \'\\\' OR notes LIKE ? ESCAPE \'\\\')',
      );
      final pattern = '%${_escapeLike(normalizedSearch)}%';
      arguments.addAll([pattern, pattern]);
    }
    switch (filter) {
      case FlowerFilter.all:
        break;
      case FlowerFilter.active:
        conditions.add('archived = 0');
      case FlowerFilter.archived:
        conditions.add('archived = 1');
    }

    final rows = await db.query(
      'flowers',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy: switch (sort) {
        FlowerSort.newest =>
          'COALESCE(created_at, updated_at, dob) DESC, id DESC',
        FlowerSort.oldest =>
          'COALESCE(created_at, updated_at, dob) ASC, id ASC',
        FlowerSort.nameAZ => 'name COLLATE NOCASE ASC, id ASC',
        FlowerSort.nameZA => 'name COLLATE NOCASE DESC, id DESC',
      },
    );
    return rows.map(Flower.fromMap).toList();
  }

  String _escapeLike(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');

  Future<Flower?> getById(int id) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'flowers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Flower.fromMap(rows.first);
  }

  Future<List<FlowerPhoto>> getPhotos(int flowerId) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'flower_images',
      where: 'flower_id = ?',
      whereArgs: [flowerId],
      orderBy: 'is_main DESC, COALESCE(taken_at, created_at) DESC, id DESC',
    );
    return rows.map(FlowerPhoto.fromMap).toList();
  }

  Future<Flower> create(Flower flower) async {
    final db = await _databaseService.database;
    final values = flower.toMap()
      ..['created_at'] = DateTime.now().toIso8601String();
    final id = await db.insert(
      'flowers',
      values,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return flower.copyWith(id: id);
  }

  Future<void> update(Flower flower) async {
    if (flower.id == null) throw ArgumentError('Для изменения требуется ID');
    final db = await _databaseService.database;
    final changed = await db.update(
      'flowers',
      flower.toMap(),
      where: 'id = ?',
      whereArgs: [flower.id],
    );
    if (changed == 0) throw StateError('Растение не найдено');
  }

  Future<void> delete(int id) async {
    final db = await _databaseService.database;
    await db.delete('flowers', where: 'id = ?', whereArgs: [id]);
  }
}
