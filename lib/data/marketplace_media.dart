import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/models/shop_model.dart';

/// Photos du catalogue conservées dans le stockage durable de l'appareil.
class MarketplaceMedia {
  MarketplaceMedia._();

  static final Map<String, Future<File?>> _pending = {};

  static Future<Directory> _directory() async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/marketplace_media');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  static String _fileName(String url) {
    var hash = 2166136261;
    for (final unit in url.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0xFFFFFFFF;
    }
    final lower = url.toLowerCase();
    final ext = lower.contains('.png')
        ? '.png'
        : lower.contains('.webp')
            ? '.webp'
            : '.jpg';
    return '${hash.toRadixString(16)}$ext';
  }

  static Future<File?> localFile(String url) async {
    final value = url.trim();
    if (value.isEmpty) return null;
    final file = File('${(await _directory()).path}/${_fileName(value)}');
    if (await file.exists() && await file.length() > 0) return file;
    return null;
  }

  static Future<File?> remember(String url) {
    final value = url.trim();
    if (value.isEmpty) return Future.value(null);
    return _pending.putIfAbsent(value, () async {
      try {
        final existing = await localFile(value);
        if (existing != null) return existing;
        final response = await http
            .get(Uri.parse(value))
            .timeout(const Duration(seconds: 20));
        if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
          return null;
        }
        final file = File('${(await _directory()).path}/${_fileName(value)}');
        await file.writeAsBytes(response.bodyBytes, flush: true);
        return file;
      } catch (_) {
        return null;
      } finally {
        _pending.remove(value);
      }
    });
  }

  static Future<void> prefetchProducts(List<ProductModel> products) async {
    final urls = <String>{};
    for (final product in products) {
      for (final media in product.media) {
        final url = ProfileCtrl.mediaUrl(media.filePath);
        if (url != null) urls.add(url);
      }
      final logo = ProfileCtrl.mediaUrl(product.shop?.logo);
      if (logo != null) urls.add(logo);
    }
    await _prefetch(urls);
  }

  static Future<void> prefetchShops(List<ShopModel> shops) async {
    final urls = <String>{};
    for (final shop in shops) {
      final logo = ProfileCtrl.mediaUrl(shop.logo);
      if (logo != null) urls.add(logo);
    }
    await _prefetch(urls);
  }

  static Future<void> _prefetch(Set<String> urls) async {
    for (final url in urls) {
      await remember(url);
    }
  }
}
