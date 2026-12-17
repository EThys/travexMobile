import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:travex/data/app_database.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/shop_model.dart';

/// Boutiques conservées sur l'appareil.
class ShopStore {
  ShopStore({AppDatabase? database}) : _db = database ?? AppDatabase.instance;

  static final ShopStore instance = ShopStore();

  final AppDatabase _db;

  Future<List<ShopModel>> all() async {
    final rows = await (_db.select(_db.localShops)
          ..orderBy([(table) => OrderingTerm.desc(table.id)]))
        .get();
    return rows
        .map((row) {
          final map = asMap(jsonDecode(row.payload));
          if (map == null) return null;
          return ShopModel.fromJson(map);
        })
        .whereType<ShopModel>()
        .toList();
  }

  Future<void> replaceAll(List<ShopModel> items) async {
    await _db.transaction(() async {
      await _db.delete(_db.localShops).go();
      await _db.batch((batch) {
        batch.insertAll(
          _db.localShops,
          [
            for (final shop in items)
              if (shop.id != 0) _companion(shop),
          ],
        );
      });
    });
  }

  Future<void> upsert(ShopModel shop) async {
    if (shop.id == 0) return;
    await _db.into(_db.localShops).insertOnConflictUpdate(_companion(shop));
  }

  Future<void> remove(int id) async {
    await (_db.delete(_db.localShops)..where((table) => table.id.equals(id))).go();
  }

  Future<void> clear() async {
    await _db.delete(_db.localShops).go();
  }

  LocalShopsCompanion _companion(ShopModel shop) {
    return LocalShopsCompanion.insert(
      id: Value(shop.id),
      sellerProfileId: Value(shop.sellerProfileId),
      payload: jsonEncode(shop.toJson()),
    );
  }
}
