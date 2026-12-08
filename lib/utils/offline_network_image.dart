import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Photo réseau avec cache disque (reste visible hors connexion une fois chargée).
class OfflineNetworkImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final Widget Function(BuildContext context, String url)? placeholder;
  final Widget Function(BuildContext context, String url, Object error)? errorWidget;
  final Duration? fadeInDuration;
  final Duration? fadeOutDuration;

  const OfflineNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
    this.fadeInDuration,
    this.fadeOutDuration,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit ?? BoxFit.cover,
      width: width,
      height: height,
      fadeInDuration: fadeInDuration ?? const Duration(milliseconds: 250),
      fadeOutDuration: fadeOutDuration ?? const Duration(milliseconds: 100),
      placeholder: (ctx, url) =>
          placeholder?.call(ctx, url) ??
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorWidget: (ctx, url, error) =>
          errorWidget?.call(ctx, url, error) ??
          const Center(child: Icon(Icons.broken_image_outlined)),
    );
  }
}
