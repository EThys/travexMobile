import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:travex/controllers/ProductCtrl.dart';
import 'package:travex/controllers/ProfileCtrl.dart';
import 'package:travex/controllers/SellerProfileCtrl.dart';
import 'package:travex/controllers/ShopCtrl.dart';
import 'package:travex/models/product_media_model.dart';
import 'package:travex/models/product_model.dart';
import 'package:travex/models/product_variant_model.dart';
import 'package:travex/models/seller_profile_model.dart';
import 'package:travex/models/shop_model.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/form_shimmer.dart';
import 'package:travex/widgets/product/product_shared.dart';

/// Photos, variantes et publication d'un produit, en trois étapes.
///
/// Un vendeur approuvé peut publier à tout moment si la boutique est active
/// et si le produit a au moins une image principale.
class ProductManagePage extends StatefulWidget {
  final int productId;

  const ProductManagePage({super.key, required this.productId});

  @override
  State<ProductManagePage> createState() => _ProductManagePageState();
}

class _ProductManagePageState extends State<ProductManagePage> {
  final _pageController = PageController();
  final _preview = PageController();
  final _products = ProductCtrl();
  ProductModel? _product;
  SellerProfileModel? _seller;
  ShopModel? _shop;
  int _step = 0;
  bool _loading = true;
  bool _busy = false;
  bool _changed = false;
  String? _uploadLabel;
  int _photoIndex = 0;
  final List<_PendingPhoto> _pending = [];
  final Set<String> _cancelled = {};
  bool _uploading = false;
  bool _sending = false;

  double get _progress => (_step + 1) / 3;
  bool get _sellerReady => _seller?.canCreateShop ?? false;
  bool get _shopReady => _shop?.status == 'active';
  bool get _photoReady => _product?.hasPhoto ?? false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _preview.dispose();
    super.dispose();
  }

  Future<void> _load({bool refresh = false}) async {
    final result = await _products.show(widget.productId, refresh: refresh);
    final seller = await SellerProfileCtrl().show(refresh: refresh);
    final shops = await ShopCtrl().list(refresh: refresh);
    if (!mounted) return;
    final product = result.data;
    ShopModel? shop;
    if (product != null) {
      for (final item in shops.data ?? const <ShopModel>[]) {
        if (item.id == product.shopId) shop = item;
      }
    }
    setState(() {
      _loading = false;
      if (product != null) _product = product;
      _seller = seller.profile;
      _shop = shop;
      final count = product?.media.length ?? 0;
      if (count == 0 || _photoIndex >= count) _photoIndex = 0;
    });
    if (!result.success && mounted) {
      AppToast.show(context, message: result.message, kind: AppToastKind.error);
    }
  }

  void _goTo(int step) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_step > 0) {
      _goTo(_step - 1);
      return;
    }
    Navigator.of(context).pop(_changed);
  }

  Future<ImageSource?> _choosePhotoSource() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: false,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: TravexColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Prendre des photos'),
                subtitle: const Text('Plusieurs prises, l’une après l’autre'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choisir dans la galerie'),
                subtitle: const Text('Plusieurs photos en une fois'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addPhoto() async {
    final source = await _choosePhotoSource();
    if (source == null || !mounted) return;
    final shots = source == ImageSource.camera
        ? await _captureSeveral()
        : await _pickFromGallery();
    if (!mounted || shots.isEmpty) return;
    await _uploadPhotos(shots);
  }

  Future<List<XFile>> _captureSeveral() async {
    final shots = <XFile>[];
    while (mounted) {
      XFile? shot;
      try {
        shot = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
      } catch (_) {
        if (mounted) {
          AppToast.show(
            context,
            message: 'Impossible d’ouvrir l’appareil photo.',
            kind: AppToastKind.error,
          );
        }
        break;
      }
      if (shot == null) break;
      shots.add(shot);
      if (!mounted) break;
      final again = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            '${shots.length} photo${shots.length > 1 ? 's' : ''} prise${shots.length > 1 ? 's' : ''}',
          ),
          content: const Text(
            'Vous pouvez en prendre une autre, ou ajouter celles-ci au produit.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Une autre'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Ajouter'),
            ),
          ],
        ),
      );
      if (again != true) break;
    }
    return shots;
  }

  Future<List<XFile>> _pickFromGallery() async {
    try {
      return await ImagePicker().pickMultiImage(
        imageQuality: 85,
        limit: 12,
      );
    } catch (_) {
      if (mounted) {
        AppToast.show(
          context,
          message: 'Impossible d’ouvrir la galerie.',
          kind: AppToastKind.error,
        );
      }
      return const [];
    }
  }

  Future<void> _uploadPhotos(List<XFile> shots) async {
    final accepted = <XFile>[];
    var skipped = 0;
    for (final shot in shots) {
      final size = await shot.length();
      if (size > 5 * 1024 * 1024) {
        skipped++;
      } else {
        accepted.add(shot);
      }
    }
    if (!mounted) return;
    if (accepted.isEmpty) {
      AppToast.show(
        context,
        message: 'Chaque photo doit faire moins de 5 Mo.',
        kind: AppToastKind.warning,
      );
      return;
    }
    setState(() {
      _pending.addAll(accepted.map((shot) => _PendingPhoto(shot.path)));
      _photoIndex = 0;
      _uploading = true;
      _uploadLabel = '1/${accepted.length}';
    });
    if (skipped > 0 && mounted) {
      AppToast.show(
        context,
        message: '$skipped photo${skipped > 1 ? 's' : ''} ignorée${skipped > 1 ? 's' : ''}, trop lourde${skipped > 1 ? 's' : ''}.',
        kind: AppToastKind.warning,
      );
    }
    unawaited(_sendPending());
  }

  Future<void> _sendPending() async {
    if (_sending) return;
    _sending = true;
    var sent = 0;
    String? failure;
    final queue = List<_PendingPhoto>.of(_pending);
    for (var i = 0; i < queue.length; i++) {
      final item = queue[i];
      if (_cancelled.contains(item.path) || item.started) continue;
      item.started = true;
      if (mounted) {
        setState(() => _uploadLabel = '${i + 1}/${queue.length}');
      }
      final result = await _products.addMedia(
        widget.productId,
        item.path,
        refresh: false,
      );
      if (_cancelled.contains(item.path)) {
        if (result.success && result.data != null) {
          await _products.removeMedia(widget.productId, result.data!.id);
        }
        continue;
      }
      if (!result.success) {
        item.failed = true;
        failure = result.message;
        continue;
      }
      sent++;
      if (mounted) {
        setState(() => _pending.removeWhere((photo) => photo.path == item.path));
      }
    }
    if (sent > 0) {
      _changed = true;
      await _load(refresh: true);
    }
    _sending = false;
    if (!mounted) return;
    setState(() {
      _uploading = _pending.any((item) => !item.failed && !item.started);
      if (!_uploading) _uploadLabel = null;
    });
    if (failure != null) {
      AppToast.show(context, message: failure, kind: AppToastKind.error);
    }
    _sending = false;
    if (_pending.any((item) => !item.started && !item.failed)) {
      await _sendPending();
    }
  }

  Future<void> _variantSheet({ProductVariantModel? variant}) async {
    final nameCtrl = TextEditingController(text: variant?.name ?? '');
    final priceCtrl = TextEditingController(text: variant?.price?.toString() ?? '');
    final saved = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: false,
      isScrollControlled: true,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        final nav = MediaQuery.viewPaddingOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 20, 24, 16 + inset + nav),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                variant == null ? 'Nouvelle variante' : 'Modifier la variante',
                style: TravexTypography.style(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: 'Nom, par exemple Rouge / M'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Prix, vide pour garder le prix du produit',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Enregistrer'),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (saved != true) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      if (!mounted) return;
      AppToast.show(
        context,
        message: 'Le nom de la variante est obligatoire.',
        kind: AppToastKind.warning,
      );
      return;
    }
    final priceText = priceCtrl.text.trim().replaceAll(',', '.');
    final result = await _products.saveVariant(
      widget.productId,
      {
        'name': name,
        'price': priceText.isEmpty ? null : num.tryParse(priceText),
        'status': variant?.status ?? 'active',
      },
      variantId: variant?.id,
    );
    if (!mounted) return;
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) {
      _changed = true;
      await _load(refresh: true);
    }
  }

  Future<void> _publish() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final product = _product;
    if (product == null) return;
    if (!_sellerReady) {
      AppToast.show(
        context,
        message: 'Le profil vendeur doit être approuvé et actif.',
        kind: AppToastKind.warning,
      );
      return;
    }
    if (!_shopReady) {
      AppToast.show(
        context,
        message: 'La boutique doit être active pour publier.',
        kind: AppToastKind.warning,
      );
      return;
    }
    if (!_photoReady) {
      AppToast.show(
        context,
        message: 'Ajoutez au moins une photo avant de publier.',
        kind: AppToastKind.warning,
      );
      return;
    }
    setState(() => _busy = true);
    final result = await _products.publish(product.id);
    if (!mounted) return;
    setState(() => _busy = false);
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) {
      _changed = true;
      if (result.data != null) {
        setState(() => _product = result.data);
      } else {
        await _load(refresh: true);
      }
    }
  }

  Future<void> _unpublish() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final product = _product;
    if (product == null) return;
    setState(() => _busy = true);
    final result = await _products.unpublish(product.id);
    if (!mounted) return;
    setState(() => _busy = false);
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) {
      _changed = true;
      if (result.data != null) {
        setState(() => _product = result.data);
      } else {
        await _load(refresh: true);
      }
    }
  }

  Future<void> _editProduct() async {
    final product = _product;
    if (product == null) return;
    final saved = await Navigator.of(context).pushNamed(
      Routes.productFormRoute,
      arguments: product,
    );
    if (saved == true) {
      _changed = true;
      await _load(refresh: true);
    }
  }

  Future<void> _deleteProduct() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: false,
      backgroundColor: TravexColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Retirer ce produit ?',
                style: TravexTypography.style(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: TravexColors.error),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Retirer'),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler'),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    final result = await _products.remove(widget.productId);
    if (!mounted) return;
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: TravexColors.white,
        body: SafeArea(
          bottom: false,
          child: _loading || product == null
              ? const FormShimmer(lines: 4)
              : Column(
                  children: [
                    LinearProgressIndicator(
                      value: _progress,
                      minHeight: 3,
                      backgroundColor: TravexColors.surface,
                      color: TravexColors.primaryDark,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _back,
                        icon: const Icon(Icons.arrow_back_rounded, size: 26),
                      ),
                    ),
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _ManageStep(
                            title: 'Les photos',
                            subtitle:
                                'La première photo devient l’image principale. Il en faut au moins une pour publier.',
                            primaryLabel: 'Suivant',
                            enabled: !_busy,
                            onPrimary: () => _goTo(1),
                            child: _photos(product),
                          ),
                          _ManageStep(
                            title: 'Les variantes',
                            subtitle:
                                'Taille, couleur ou autre option. Vous pouvez passer cette étape.',
                            primaryLabel: 'Suivant',
                            enabled: !_busy,
                            onPrimary: () => _goTo(2),
                            child: _variants(product),
                          ),
                          _ManageStep(
                            title: product.isPublished ? 'Produit publié' : 'Publier',
                            subtitle: product.isPublished
                                ? 'Vous pouvez le remettre en brouillon à tout moment.'
                                : 'Publiez dès que le vendeur est approuvé, la boutique active et qu’une photo est en place.',
                            primaryLabel: product.isPublished
                                ? 'Remettre en brouillon'
                                : 'Publier le produit',
                            enabled: !_busy &&
                                (product.isPublished ||
                                    (_sellerReady && _shopReady && _photoReady)),
                            loading: _busy,
                            onPrimary: product.isPublished ? _unpublish : _publish,
                            secondaryLabel: 'Terminer',
                            onSecondary: () => Navigator.of(context).pop(_changed),
                            child: _publishBody(product),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  int get _photoCount => _pending.length + (_product?.media.length ?? 0);

  Widget _photos(ProductModel product) {
    final media = product.media;
    final count = _pending.length + media.length;
    final index = count == 0 ? 0 : _photoIndex.clamp(0, count - 1);
    final currentMedia = index >= _pending.length && media.isNotEmpty
        ? media[index - _pending.length]
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (count == 0)
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: TravexColors.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.photo_library_outlined,
                  size: 36,
                  color: TravexColors.textMuted,
                ),
                const SizedBox(height: 10),
                Text(
                  'Aucune photo pour le moment.',
                  style: TravexTypography.style(
                    color: TravexColors.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          )
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 280,
              width: double.infinity,
              child: PageView.builder(
                controller: _preview,
                itemCount: count,
                onPageChanged: (value) => setState(() => _photoIndex = value),
                itemBuilder: (context, photoIndex) => _photoPreview(photoIndex, media),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 78,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: count,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, photoIndex) {
                final selected = photoIndex == index;
                final pending = photoIndex < _pending.length
                    ? _pending[photoIndex]
                    : null;
                final item = pending == null ? media[photoIndex - _pending.length] : null;
                return GestureDetector(
                  onTap: () {
                    setState(() => _photoIndex = photoIndex);
                    if (_preview.hasClients) _preview.jumpToPage(photoIndex);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 72,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? TravexColors.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: pending != null
                              ? Image.file(File(pending.path), fit: BoxFit.cover)
                              : ProductNetworkImage(
                                  url: ProfileCtrl.mediaUrl(item!.filePath),
                                  fit: BoxFit.cover,
                                ),
                        ),
                        if (pending != null && !pending.failed)
                          const ColoredBox(
                            color: Color(0x66000000),
                            child: Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: TravexColors.white,
                                ),
                              ),
                            ),
                          ),
                        if (item?.isPrimary ?? false)
                          const Positioned(
                            left: 4,
                            bottom: 4,
                            child: Icon(
                              Icons.star_rounded,
                              color: Color(0xFFF5C451),
                              size: 16,
                            ),
                          ),
                        Positioned(
                          right: 2,
                          top: 2,
                          child: GestureDetector(
                            onTap: () => _deleteAt(photoIndex, media),
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: TravexColors.error,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 14,
                                color: TravexColors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: currentMedia == null || currentMedia.isPrimary
                      ? null
                      : () => _makePrimary(currentMedia),
                  icon: const Icon(Icons.star_outline_rounded, size: 18),
                  label: Text(
                    currentMedia?.isPrimary == true
                        ? 'Principale'
                        : 'Définir principale',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _addPhoto,
                style: IconButton.styleFrom(
                  backgroundColor: TravexColors.primaryDark,
                  foregroundColor: TravexColors.white,
                ),
                icon: const Icon(Icons.add_photo_alternate_outlined),
              ),
            ],
          ),
          if (_uploading)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Envoi en arrière-plan ${_uploadLabel ?? ''}',
                style: TravexTypography.style(
                  fontSize: 12,
                  color: TravexColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
        if (count == 0) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _addPhoto,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Ajouter des photos'),
          ),
        ],
      ],
    );
  }

  Widget _photoPreview(int index, List<ProductMediaModel> media) {
    if (index < _pending.length) {
      return Image.file(File(_pending[index].path), fit: BoxFit.cover);
    }
    final item = media[index - _pending.length];
    return ProductNetworkImage(
      url: ProfileCtrl.mediaUrl(item.filePath),
      fit: BoxFit.cover,
    );
  }

  Future<void> _deleteAt(int index, List<ProductMediaModel> media) async {
    if (index < _pending.length) {
      final pending = _pending[index];
      setState(() {
        _cancelled.add(pending.path);
        _pending.removeAt(index);
        if (_photoIndex >= _photoCount) _photoIndex = 0;
      });
      return;
    }
    await _removePhoto(media[index - _pending.length]);
  }

  Future<void> _makePrimary(ProductMediaModel media) async {
    final result = await _products.setPrimaryMedia(widget.productId, media.id);
    if (!mounted) return;
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) {
      _changed = true;
      _photoIndex = 0;
      await _load(refresh: true);
    }
  }

  Future<void> _removePhoto(ProductMediaModel media) async {
    final result = await _products.removeMedia(widget.productId, media.id);
    if (!mounted) return;
    AppToast.show(
      context,
      message: result.message,
      kind: result.success ? AppToastKind.success : AppToastKind.error,
    );
    if (result.success) {
      _changed = true;
      await _load(refresh: true);
    }
  }

  Widget _variants(ProductModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.variants.isEmpty)
          Text(
            'Aucune variante. Le prix du produit s’applique.',
            style: TravexTypography.style(color: TravexColors.textMuted, height: 1.4),
          )
        else
          for (final variant in product.variants)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                variant.name,
                style: TravexTypography.style(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                variant.price == null
                    ? 'Prix du produit'
                    : '${variant.effectivePrice ?? variant.price}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _variantSheet(variant: variant),
                    icon: const Icon(Icons.edit_rounded, size: 20),
                  ),
                  IconButton(
                    onPressed: () async {
                      final result =
                          await _products.removeVariant(product.id, variant.id);
                      if (!mounted) return;
                      AppToast.show(
                        context,
                        message: result.message,
                        kind: result.success ? AppToastKind.success : AppToastKind.error,
                      );
                      if (result.success) {
                        _changed = true;
                        await _load(refresh: true);
                      }
                    },
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _variantSheet(),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Ajouter une variante'),
        ),
      ],
    );
  }

  Widget _publishBody(ProductModel product) {
    final price = product.currency?.symbol == null
        ? '${product.price}'
        : '${product.price} ${product.currency!.symbol}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.title,
          style: TravexTypography.style(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          '$price · ${product.shop?.name ?? _shop?.name ?? 'Boutique'}',
          style: TravexTypography.style(
            color: TravexColors.primaryDark,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 20),
        _CheckRow(ok: _sellerReady, label: 'Vendeur approuvé et actif'),
        _CheckRow(ok: _shopReady, label: 'Boutique active'),
        _CheckRow(ok: _photoReady, label: 'Au moins une photo'),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.edit_outlined,
                label: 'Modifier',
                onTap: _editProduct,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.delete_outline_rounded,
                label: 'Supprimer',
                danger: true,
                onTap: _deleteProduct,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ManageStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final String primaryLabel;
  final bool enabled;
  final bool loading;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const _ManageStep({
    required this.title,
    required this.subtitle,
    required this.child,
    required this.primaryLabel,
    required this.enabled,
    required this.onPrimary,
    this.loading = false,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(28, 8, 28, 16 + bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TravexTypography.style(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: TravexTypography.style(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: TravexColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          Expanded(child: SingleChildScrollView(child: child)),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: enabled ? onPrimary : null,
              style: FilledButton.styleFrom(
                disabledBackgroundColor: const Color(0xFFE7E9EE),
                disabledForegroundColor: TravexColors.textMuted,
              ),
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: TravexColors.white,
                      ),
                    )
                  : Text(primaryLabel),
            ),
          ),
          if (secondaryLabel != null && onSecondary != null)
            Center(
              child: TextButton(
                onPressed: onSecondary,
                child: Text(secondaryLabel!),
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingPhoto {
  final String path;
  bool started = false;
  bool failed = false;

  _PendingPhoto(this.path);
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? TravexColors.error : TravexColors.primaryDark;
    final background = danger ? const Color(0xFFFDECEC) : const Color(0xFFE7F6F4);
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                style: TravexTypography.style(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  final bool ok;
  final String label;

  const _CheckRow({required this.ok, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: ok ? TravexColors.success : TravexColors.textMuted,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TravexTypography.style(
                fontWeight: FontWeight.w600,
                color: ok ? TravexColors.textMain : TravexColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
