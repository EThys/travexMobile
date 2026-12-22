import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:travex/data/marketplace_media.dart';

/// Photo réseau avec copie locale durable, visible hors connexion.
class OfflineNetworkImage extends StatefulWidget {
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
  State<OfflineNetworkImage> createState() => _OfflineNetworkImageState();
}

class _OfflineNetworkImageState extends State<OfflineNetworkImage> {
  File? _local;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(OfflineNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _local = null;
      _resolve();
    }
  }

  Future<void> _resolve() async {
    final url = widget.imageUrl;
    final saved = await MarketplaceMedia.localFile(url);
    if (!mounted || widget.imageUrl != url) return;
    if (saved != null) {
      setState(() => _local = saved);
      return;
    }
    final downloaded = await MarketplaceMedia.remember(url);
    if (!mounted || widget.imageUrl != url || downloaded == null) return;
    setState(() => _local = downloaded);
  }

  @override
  Widget build(BuildContext context) {
    final local = _local;
    if (local != null) {
      return Image.file(
        local,
        fit: widget.fit ?? BoxFit.cover,
        width: widget.width,
        height: widget.height,
        errorBuilder: (context, error, stack) =>
            widget.errorWidget?.call(context, widget.imageUrl, error) ??
            const Center(child: Icon(Icons.broken_image_outlined)),
      );
    }
    return CachedNetworkImage(
      imageUrl: widget.imageUrl,
      fit: widget.fit ?? BoxFit.cover,
      width: widget.width,
      height: widget.height,
      fadeInDuration: widget.fadeInDuration ?? const Duration(milliseconds: 250),
      fadeOutDuration:
          widget.fadeOutDuration ?? const Duration(milliseconds: 100),
      placeholder: (ctx, url) =>
          widget.placeholder?.call(ctx, url) ??
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorWidget: (ctx, url, error) =>
          widget.errorWidget?.call(ctx, url, error) ??
          const Center(child: Icon(Icons.broken_image_outlined)),
    );
  }
}
