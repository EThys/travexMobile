import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:travex/data/app_database.dart';
import 'package:travex/models/category_model.dart';
import 'package:travex/models/currency_model.dart';
import 'package:travex/models/json_helpers.dart';

/// Catégories et devises conservées sur l'appareil.
class CatalogStore {
  CatalogStore({AppDatabase? database}) : _db = database ?? AppDatabase.instance;

  static final CatalogStore instance = CatalogStore();

  final AppDatabase _db;

  Future<List<CategoryModel>> categories() async {
    final rows = await (_db.select(_db.localCategories)
          ..orderBy([(table) => OrderingTerm.asc(table.id)]))
        .get();
    return rows
        .map((row) {
          final map = asMap(jsonDecode(row.payload));
          if (map == null) return null;
          return CategoryModel.fromJson(map);
        })
        .whereType<CategoryModel>()
        .toList();
  }

  Future<void> saveCategories(List<CategoryModel> items) async {
    await _db.transaction(() async {
      await _db.delete(_db.localCategories).go();
      await _db.batch((batch) {
        batch.insertAll(_db.localCategories, [
          for (final item in items)
            if (item.id != 0)
              LocalCategoriesCompanion.insert(
                id: Value(item.id),
                payload: jsonEncode(item.toJson()),
              ),
        ]);
      });
    });
  }

  Future<List<CurrencyModel>> currencies() async {
    final rows = await (_db.select(_db.localCurrencies)
          ..orderBy([(table) => OrderingTerm.asc(table.id)]))
        .get();
    return rows
        .map((row) {
          final map = asMap(jsonDecode(row.payload));
          if (map == null) return null;
          return CurrencyModel.fromJson(map);
        })
        .whereType<CurrencyModel>()
        .toList();
  }

  Future<void> saveCurrencies(List<CurrencyModel> items) async {
    await _db.transaction(() async {
      await _db.delete(_db.localCurrencies).go();
      await _db.batch((batch) {
        batch.insertAll(_db.localCurrencies, [
          for (final item in items)
            if (item.id != 0)
              LocalCurrenciesCompanion.insert(
                id: Value(item.id),
                payload: jsonEncode(item.toJson()),
              ),
        ]);
      });
    });
  }

  Future<void> clear() async {
    await _db.delete(_db.localCategories).go();
    await _db.delete(_db.localCurrencies).go();
  }
}
