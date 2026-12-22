import 'package:travex/data/catalog_listing.dart';
import 'package:travex/data/catalog_store.dart';
import 'package:travex/data/marketplace_store.dart';
import 'package:travex/models/category_model.dart';
import 'package:travex/models/json_helpers.dart';
import 'package:travex/models/listing.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/utils/requetes.dart';

class CatalogBrowseCall<T> {
  final bool success;
  final String message;
  final T? data;

  const CatalogBrowseCall({
    required this.success,
    required this.message,
    this.data,
  });
}

class CatalogShopDetail {
  final ShopModel shop;
  final List<TravexListing> products;

  const CatalogShopDetail({required this.shop, required this.products});
}

/// Catalogue public : publications et boutiques visibles sans compte vendeur.
class CatalogBrowseCtrl {
  static List<TravexListing> cachedProducts = const [];
  static List<ShopModel> cachedShops = const [];

  Future<CatalogBrowseCall<List<TravexListing>>> products({
    bool refresh = false,
    bool allowCache = true,
    int? shopId,
    int? categoryId,
    String? query,
  }) async {
    final search = query?.trim() ?? '';
    if (cachedProducts.isEmpty) {
      cachedProducts = (await MarketplaceStore.instance.products())
          .map(listingFromProduct)
          .toList();
    }
    if (!refresh &&
        allowCache &&
        shopId == null &&
        categoryId == null &&
        search.isEmpty &&
        cachedProducts.isNotEmpty) {
      return CatalogBrowseCall(
        success: true,
        message: 'Publications enregistrées.',
        data: cachedProducts,
      );
    }

    final items = <ProductModel>[];
    var page = 1;
    var lastPage = 1;
    while (page <= lastPage) {
      final query = <String>[
        'page=$page',
        'per_page=30',
        if (refresh) '_=${DateTime.now().millisecondsSinceEpoch}',
        if (shopId != null) 'shop_id=$shopId',
        if (categoryId != null) 'category_id=$categoryId',
        if (search.isNotEmpty) 'q=${Uri.encodeQueryComponent(search)}',
      ];
      final body = await getDataAllowErrorJson(
        '${Routes.apiMarketplaceProducts}?${query.join('&')}',
        extraHeaders: refresh
            ? const {
                'Cache-Control': 'no-cache',
                'Pragma': 'no-cache',
              }
            : null,
      );
      final root = asMap(body);
      if (root == null) {
        return _offlineProducts(
          shopId: shopId,
          categoryId: categoryId,
          search: search,
        );
      }
      if (root['success'] == false) {
        return CatalogBrowseCall(
          success: false,
          message: root['message']?.toString() ?? 'Publications indisponibles.',
        );
      }
      items.addAll(_list(root['data'], ProductModel.fromJson));
      lastPage = asInt(asMap(root['meta'])?['last_page']) ??
          asInt(asMap(asMap(root['data'])?['meta'])?['last_page']) ??
          1;
      page++;
    }

    final listings = items.map(listingFromProduct).toList();
    if (shopId == null && categoryId == null && search.isEmpty) {
      cachedProducts = listings;
      await MarketplaceStore.instance.replaceProducts(items);
    } else {
      for (final product in items) {
        await MarketplaceStore.instance.upsertProduct(product);
      }
    }
    return CatalogBrowseCall(
      success: true,
      message: 'Publications récupérées.',
      data: listings,
    );
  }

  Future<CatalogBrowseCall<List<ShopModel>>> shops({bool refresh = false}) async {
    if (cachedShops.isEmpty) {
      cachedShops = await MarketplaceStore.instance.shops();
    }
    if (!refresh && cachedShops.isNotEmpty) {
      return CatalogBrowseCall(
        success: true,
        message: 'Boutiques enregistrées.',
        data: cachedShops,
      );
    }
    final items = <ShopModel>[];
    var page = 1;
    var lastPage = 1;
    while (page <= lastPage) {
      final body = await getDataAllowErrorJson(
        '${Routes.apiCatalogShops}?page=$page&per_page=30',
      );
      final root = asMap(body);
      if (root == null) {
        final saved = cachedShops.isNotEmpty
            ? cachedShops
            : await MarketplaceStore.instance.shops();
        if (saved.isNotEmpty) {
          cachedShops = saved;
          return CatalogBrowseCall(
            success: true,
            message: 'Boutiques enregistrées.',
            data: saved,
          );
        }
        return const CatalogBrowseCall(
          success: false,
          message: 'Impossible de joindre le serveur.',
        );
      }
      if (root['success'] == false) {
        return CatalogBrowseCall(
          success: false,
          message: root['message']?.toString() ?? 'Boutiques indisponibles.',
        );
      }
      items.addAll(_list(root['data'], ShopModel.fromJson));
      lastPage = asInt(asMap(asMap(root['data'])?['meta'])?['last_page']) ?? 1;
      page++;
    }
    cachedShops = items;
    await MarketplaceStore.instance.replaceShops(items);
    return CatalogBrowseCall(
      success: true,
      message: 'Boutiques récupérées.',
      data: items,
    );
  }

  Future<CatalogBrowseCall<CatalogShopDetail>> shop(int id) async {
    final body = await getDataAllowErrorJson(Routes.apiCatalogShop(id));
    final root = asMap(body);
    if (root == null) {
      return _offlineShop(id);
    }
    if (root['success'] == false) {
      return CatalogBrowseCall(
        success: false,
        message: root['message']?.toString() ?? 'Boutique introuvable.',
      );
    }
    final data = asMap(root['data']);
    final shopMap = asMap(data?['shop']);
    if (shopMap == null) {
      return const CatalogBrowseCall(
        success: false,
        message: 'Boutique introuvable.',
      );
    }
    final listed = await products(refresh: true, shopId: id);
    final shopProducts = listed.success && listed.data != null
        ? listed.data!
        : _list(data?['products'], ProductModel.fromJson)
            .map(listingFromProduct)
            .toList();
    final shop = ShopModel.fromJson(shopMap);
    await MarketplaceStore.instance.upsertShop(shop);
    return CatalogBrowseCall(
      success: true,
      message: 'Boutique récupérée.',
      data: CatalogShopDetail(
        shop: shop,
        products: shopProducts,
      ),
    );
  }

  /// Détail public d'une publication, sans compte.
  Future<CatalogBrowseCall<ProductModel>> product(int id) async {
    final body = await getDataAllowErrorJson(Routes.apiMarketplaceProduct(id));
    final root = asMap(body);
    if (root == null) {
      final saved = await MarketplaceStore.instance.product(id);
      if (saved != null) {
        return CatalogBrowseCall(
          success: true,
          message: 'Publication enregistrée.',
          data: saved,
        );
      }
      return const CatalogBrowseCall(
        success: false,
        message: 'Impossible de joindre le serveur.',
      );
    }
    if (root['success'] == false) {
      return CatalogBrowseCall(
        success: false,
        message: root['message']?.toString() ?? 'Produit introuvable.',
      );
    }
    final data = asMap(root['data']);
    if (data == null) {
      return const CatalogBrowseCall(
        success: false,
        message: 'Produit introuvable.',
      );
    }
    final product = ProductModel.fromJson(data);
    await MarketplaceStore.instance.upsertProduct(product);
    return CatalogBrowseCall(
      success: true,
      message: 'Produit récupéré.',
      data: product,
    );
  }

  Future<CatalogBrowseCall<List<CategoryModel>>> categories() async {
    final body = await getDataAllowErrorJson(Routes.apiCatalogCategories);
    final root = asMap(body);
    if (root == null || root['success'] == false) {
      final saved = await CatalogStore.instance.categories();
      return CatalogBrowseCall(
        success: saved.isNotEmpty,
        message: saved.isNotEmpty
            ? 'Catégories enregistrées.'
            : (root?['message']?.toString() ?? 'Catégories indisponibles.'),
        data: saved,
      );
    }
    final items = _list(root['data'], CategoryModel.fromJson);
    if (items.isNotEmpty) {
      await CatalogStore.instance.saveCategories(items);
    }
    return CatalogBrowseCall(
      success: true,
      message: 'Catégories récupérées.',
      data: items,
    );
  }

  Future<CatalogBrowseCall<List<TravexListing>>> _offlineProducts({
    int? shopId,
    int? categoryId,
    String search = '',
  }) async {
    final saved = await MarketplaceStore.instance.products(
      shopId: shopId,
      categoryId: categoryId,
      query: search,
    );
    if (saved.isEmpty &&
        shopId == null &&
        categoryId == null &&
        search.isEmpty &&
        cachedProducts.isNotEmpty) {
      return CatalogBrowseCall(
        success: true,
        message: 'Publications enregistrées.',
        data: cachedProducts,
      );
    }
    if (saved.isEmpty) {
      return const CatalogBrowseCall(
        success: false,
        message: 'Impossible de joindre le serveur.',
      );
    }
    final listings = saved.map(listingFromProduct).toList();
    if (shopId == null && categoryId == null && search.isEmpty) {
      cachedProducts = listings;
    }
    return CatalogBrowseCall(
      success: true,
      message: 'Publications enregistrées.',
      data: listings,
    );
  }

  Future<CatalogBrowseCall<CatalogShopDetail>> _offlineShop(int id) async {
    final shop = await MarketplaceStore.instance.shop(id);
    if (shop == null) {
      return const CatalogBrowseCall(
        success: false,
        message: 'Impossible de joindre le serveur.',
      );
    }
    final products = await MarketplaceStore.instance.products(shopId: id);
    return CatalogBrowseCall(
      success: true,
      message: 'Boutique enregistrée.',
      data: CatalogShopDetail(
        shop: shop,
        products: products.map(listingFromProduct).toList(),
      ),
    );
  }

  List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) parse) {
    final raw = data is List
        ? data
        : data is Map
            ? data['data']
            : null;
    if (raw is! List) return const [];
    return raw
        .map((item) => asMap(item))
        .whereType<Map<String, dynamic>>()
        .map(parse)
        .toList();
  }
}
