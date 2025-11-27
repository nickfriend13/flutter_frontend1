// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Simple Movie model
class Movie {
  final int id;
  final String title;
  final int year;

  Movie(this.id, this.title, this.year);

  factory Movie.fromJson(Map<String, dynamic> json) =>
      Movie(json['id'], json['title'], json['year']);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Benchmark JSON vs SQLite', () {
    final sampleJson = List.generate(
      10000,
      (i) => {'id': i, 'title': 'Movie $i', 'year': 2000 + (i % 20)},
    );

    test('JSON parsing benchmark', () {
      final stopwatch = Stopwatch()..start();
      final movies = sampleJson.map((j) => Movie.fromJson(j)).toList();
      stopwatch.stop();
      print(
          'JSON parsed ${movies.length} movies in ${stopwatch.elapsedMilliseconds} ms');
    });

    test('SQLite query benchmark', () async {
      sqfliteFfiInit();
      final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);

      await db.execute(
          'CREATE TABLE movies (id INTEGER, title TEXT, year INTEGER)');
      final batch = db.batch();
      for (var j in sampleJson) {
        batch.insert('movies', j);
      }
      await batch.commit(noResult: true);

      final stopwatch = Stopwatch()..start();
      final result = await db.query('movies');
      final movies = result
          .map((r) =>
              Movie(r['id'] as int, r['title'] as String, r['year'] as int))
          .toList();
      stopwatch.stop();
      print(
          'SQLite queried ${movies.length} movies in ${stopwatch.elapsedMilliseconds} ms');

      await db.close();
    });
  });
}
