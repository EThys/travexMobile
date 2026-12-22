import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/product/product_shared.dart';

/// Galerie produit type e-commerce (swipe, dots, hero optionnel).
class ProductGallery extends StatefulWidget {
  final List<String> imageUrls;
  final double height;
  final BorderRadius borderRadius;
  final int page;
  final String? heroTag;
  final ValueChanged<int>? onPageChanged;
  final VoidCallback? onImageTap;
  final List<Widget> overlays;

  const ProductGallery({
    super.key,
    required this.imageUrls,
    this.height = 360,
    this.borderRadius = BorderRadius.zero,
    this.page = 0,
    this.heroTag,
    this.onPageChanged,
    this.onImageTap,
    this.overlays = const [],
  });

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  late final PageController _controller;
  int _index = 0;
  Timer? _autoplay;
  bool _holding = false;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _armAutoplay();
  }

  @override
  void didUpdateWidget(ProductGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrls.isEmpty) return;
    final next = widget.page.clamp(0, widget.imageUrls.length - 1);
    if (oldWidget.imageUrls.length != widget.imageUrls.length ||
        (widget.page != oldWidget.page && next != _index)) {
      _index = next;
      if (_controller.hasClients) _controller.jumpToPage(next);
      _armAutoplay();
    }
  }

  @override
  void dispose() {
    _autoplay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _armAutoplay() {
    _autoplay?.cancel();
    if (_holding || widget.imageUrls.length < 2) return;
    _autoplay = Timer(const Duration(seconds: 6), _advance);
  }

  void _advance() {
    if (!mounted || _holding || !_controller.hasClients) {
      _armAutoplay();
      return;
    }
    final next = (_index + 1) % widget.imageUrls.length;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  void _hold(bool value) {
    _holding = value;
    if (value) {
      _autoplay?.cancel();
    } else {
      _armAutoplay();
    }
  }

  Future<void> _openZoom() async {
    final urls = widget.imageUrls.where((url) => url.trim().isNotEmpty).toList();
    if (urls.isEmpty) {
      widget.onImageTap?.call();
      return;
    }
    _hold(true);
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => ProductImageViewer(
          imageUrls: urls,
          initialIndex: _index.clamp(0, urls.length - 1),
        ),
      ),
    );
    if (mounted) _hold(false);
    widget.onImageTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.imageUrls.isEmpty ? <String?>[null] : widget.imageUrls;

    Widget gallery = SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Listener(
            onPointerDown: (_) => _hold(true),
            onPointerUp: (_) => _hold(false),
            onPointerCancel: (_) => _hold(false),
            child: PageView.builder(
              controller: _controller,
              itemCount: urls.length,
              onPageChanged: (i) {
                setState(() => _index = i);
                widget.onPageChanged?.call(i);
                _armAutoplay();
              },
              itemBuilder: (context, i) {
                final image = ProductNetworkImage(
                  url: urls[i],
                  fit: BoxFit.cover,
                  fallbackIcon: Icons.shopping_bag_outlined,
                );
                return GestureDetector(
                  onTap: _openZoom,
                  child: image,
                );
              },
            ),
          ),
          ...widget.overlays,
          if (urls.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: TravexColors.primaryDark.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: SmoothPageIndicator(
                    controller: _controller,
                    count: urls.length,
                    effect: const ExpandingDotsEffect(
                      dotHeight: 6,
                      dotWidth: 6,
                      expansionFactor: 3,
                      spacing: 5,
                      activeDotColor: TravexColors.white,
                      dotColor: Color(0x66FFFFFF),
                    ),
                  ),
                ),
              ),
            ),
          if (urls.length > 1)
            Positioned(
              top: 14,
              right: 14,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Container(
                  key: ValueKey(_index),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: TravexColors.primaryDark.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${_index + 1}/${urls.length}',
                    style: const TextStyle(
                      color: TravexColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (widget.heroTag != null) {
      gallery = Hero(tag: widget.heroTag!, child: gallery);
    }

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: ColoredBox(
        color: TravexColors.surface,
        child: gallery,
      ),
    );
  }
}

/// Plein écran : glisser entre les photos, pincer pour zoomer.
class ProductImageViewer extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const ProductImageViewer({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
  });

  @override
  State<ProductImageViewer> createState() => _ProductImageViewerState();
}

class _ProductImageViewerState extends State<ProductImageViewer> {
  late final PageController _pages;
  late int _index;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.imageUrls.length - 1);
    _pages = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView.builder(
              controller: _pages,
              physics: _zoomed
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              itemCount: widget.imageUrls.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                return _ZoomableImage(
                  url: widget.imageUrls[i],
                  onZoomChanged: (zoomed) {
                    if (_zoomed == zoomed) return;
                    setState(() => _zoomed = zoomed);
                  },
                );
              },
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                    const Spacer(),
                    if (widget.imageUrls.length > 1)
                      Text(
                        '${_index + 1}/${widget.imageUrls.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomableImage extends StatefulWidget {
  final String url;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomableImage({required this.url, required this.onZoomChanged});

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> {
  final _transform = TransformationController();

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransform);
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransform);
    _transform.dispose();
    super.dispose();
  }

  void _onTransform() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.04;
    widget.onZoomChanged(zoomed);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return InteractiveViewer(
          transformationController: _transform,
          minScale: 1,
          maxScale: 4,
          child: SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: ProductNetworkImage(
              url: widget.url,
              fit: BoxFit.contain,
              width: constraints.maxWidth,
              height: constraints.maxHeight,
            ),
          ),
        );
      },
    );
  }
}
