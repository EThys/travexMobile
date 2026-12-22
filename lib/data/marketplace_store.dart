import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:travex/data/app_database.dart';
import 'package:travex/data/marketplace_media.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/models/shop_model.dart';

/// Publications et boutiques publiques conservées sur l'appareil.
class MarketplaceStore {
  MarketplaceStore({AppDatabase? database})
      : _db = database ?? AppDatabase.instance;

  static final MarketplaceStore instance = MarketplaceStore();

  final AppDatabase _db;

  Future<List<ProductModel>> products({
    int? shopId,
    int? categoryId,
    String? query,
  }) async {
    final rows = await (_db.select(_db.localMarketplaceProducts)
          ..orderBy([(table) => OrderingTerm.asc(table.position)]))
        .get();
    final search = query?.trim().toLowerCase() ?? '';
    return rows
        .map((row) {
          final map = asMap(jsonDecode(row.payload));
          if (map == null) return null;
          return ProductModel.fromJson(map);
        })
        .whereType<ProductModel>()
        .where((product) {
          if (shopId != null && product.shopId != shopId) return false;
          if (categoryId != null && product.categoryId != categoryId) {
            return false;
          }
          if (search.isEmpty) return true;
          final haystack = [
            product.title,
            product.description ?? '',
            product.category?.name ?? '',
            product.shop?.name ?? '',
          ].join(' ').toLowerCase();
          return haystack.contains(search);
        })
        .toList();
  }

  Future<ProductModel?> product(int id) async {
    final row = await (_db.select(_db.localMarketplaceProducts)
          ..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    final map = asMap(jsonDecode(row.payload));
    if (map == null) return null;
    return ProductModel.fromJson(map);
  }

  Future<void> replaceProducts(List<ProductModel> items) async {
    await _db.transaction(() async {
      await _db.delete(_db.localMarketplaceProducts).go();
      await _db.batch((batch) {
        batch.insertAll(_db.localMarketplaceProducts, [
          for (var i = 0; i < items.length; i++)
            if (items[i].id != 0) _productCompanion(items[i], i),
        ]);
      });
    });
    unawaited(MarketplaceMedia.prefetchProducts(items));
  }

  Future<void> upsertProduct(ProductModel product) async {
    if (product.id == 0) return;
    await _db
        .into(_db.localMarketplaceProducts)
        .insertOnConflictUpdate(_productCompanion(product, 0));
    unawaited(MarketplaceMedia.prefetchProducts([product]));
  }

  Future<List<ShopModel>> shops() async {
    final rows = await (_db.select(_db.localCatalogShops)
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

  Future<ShopModel?> shop(int id) async {
    final row = await (_db.select(_db.localCatalogShops)
          ..where((table) => table.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    final map = asMap(jsonDecode(row.payload));
    if (map == null) return null;
    return ShopModel.fromJson(map);
  }

  Future<void> replaceShops(List<ShopModel> items) async {
    await _db.transaction(() async {
      await _db.delete(_db.localCatalogShops).go();
      await _db.batch((batch) {
        batch.insertAll(_db.localCatalogShops, [
          for (final shop in items)
            if (shop.id != 0)
              LocalCatalogShopsCompanion.insert(
                id: Value(shop.id),
                payload: jsonEncode(shop.toJson()),
              ),
        ]);
      });
    });
    unawaited(MarketplaceMedia.prefetchShops(items));
  }

  Future<void> upsertShop(ShopModel shop) async {
    if (shop.id == 0) return;
    await _db.into(_db.localCatalogShops).insertOnConflictUpdate(
          LocalCatalogShopsCompanion.insert(
            id: Value(shop.id),
            payload: jsonEncode(shop.toJson()),
          ),
        );
    unawaited(MarketplaceMedia.prefetchShops([shop]));
  }

  LocalMarketplaceProductsCompanion _productCompanion(
    ProductModel product,
    int position,
  ) {
    return LocalMarketplaceProductsCompanion.insert(
      id: Value(product.id),
      shopId: Value(product.shopId),
      categoryId: Value(product.categoryId),
      position: Value(position),
      payload: jsonEncode(product.toJson()),
    );
  }
}
