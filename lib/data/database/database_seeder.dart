import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import 'app_database.dart';

/// Seeder untuk memasukkan data awal dari JSON asset ke database.
/// Seeding hanya dilakukan sekali (saat install pertama).
class DatabaseSeeder {
  final AppDatabase _db;

  DatabaseSeeder(this._db);

  /// Jalankan seeding jika belum pernah dilakukan.
  Future<void> seedIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final alreadySeeded = prefs.getBool(AppConstants.seedingDoneKey) ?? false;

    if (alreadySeeded) return;

    // Double-check: cek apakah tabel sudah ada datanya
    final count = await _db.getWordPairCount();
    if (count > 0) {
      await prefs.setBool(AppConstants.seedingDoneKey, true);
      return;
    }

    await _seedWordPairs();
    await prefs.setBool(AppConstants.seedingDoneKey, true);
  }

  Future<void> _seedWordPairs() async {
    final jsonString =
        await rootBundle.loadString('assets/data/undercover_words.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    final pairs = jsonList.map((pair) {
      final List<dynamic> words = pair;
      return WordPairEntriesCompanion(
        wordA: Value(words[0] as String),
        wordB: Value(words[1] as String),
      );
    }).toList();

    await _db.insertWordPairs(pairs);
  }
}
