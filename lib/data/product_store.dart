import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:travex/data/app_database.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/product_model.dart';

/// Produits du vendeur conservés sur l'appareil.
class ProductStore {
  ProductStore({AppDatabase? database}) : _db = database ?? AppDatabase.instance;

  static final ProductStore instance = ProductStore();

  final AppDatabase _db;

  Future<List<ProductModel>> all() async {
    final rows = await (_db.select(_db.localProducts)
          ..orderBy([(table) => OrderingTerm.desc(table.id)]))
        .get();
    return rows
        .map((row) {
          final map = asMap(jsonDecode(row.payload));
          if (map == null) return null;
          return ProductModel.fromJson(map);
        })
        .whereType<ProductModel>()
        .toList();
  }

  Future<ProductModel?> byId(int id) async {
    final row = await (_db.select(_db.localProducts)
          ..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    final map = asMap(jsonDecode(row.payload));
    if (map == null) return null;
    return ProductModel.fromJson(map);
  }

  Future<void> replaceAll(List<ProductModel> items) async {
    await _db.transaction(() async {
      await _db.delete(_db.localProducts).go();
      await _db.batch((batch) {
        batch.insertAll(
          _db.localProducts,
          [
            for (final product in items)
              if (product.id != 0) _companion(product),
          ],
        );
      });
    });
  }

  Future<void> upsert(ProductModel product) async {
    if (product.id == 0) return;
    await _db.into(_db.localProducts).insertOnConflictUpdate(_companion(product));
  }

  Future<void> remove(int id) async {
    await (_db.delete(_db.localProducts)..where((table) => table.id.equals(id))).go();
  }

  Future<void> clear() async {
    await _db.delete(_db.localProducts).go();
  }

  LocalProductsCompanion _companion(ProductModel product) {
    return LocalProductsCompanion.insert(
      id: Value(product.id),
      shopId: Value(product.shopId),
      payload: jsonEncode(product.toJson()),
    );
  }
}
