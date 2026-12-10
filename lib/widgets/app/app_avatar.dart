import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/product/product_shared.dart';

class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final double size;
  final bool online;
  final bool verified;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = 48,
    this.online = false,
    this.verified = false,
    this.onTap,
    this.backgroundColor,
  });

  String get _initials {
    final n = (name ?? '').trim();
    if (n.isEmpty) return 'T';
    final parts = n.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: imageUrl == null || imageUrl!.isEmpty
            ? TravexColors.gradientBrand
            : null,
        color: backgroundColor ?? TravexColors.surface,
        border: Border.all(color: TravexColors.white, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? ProductNetworkImage(
              url: imageUrl,
              fit: BoxFit.cover,
              fallbackIcon: Icons.person_rounded,
            )
          : Center(
              child: Text(
                _initials,
                style: TravexTypography.style(
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w800,
                  color: TravexColors.white,
                ),
              ),
            ),
    );

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size + (verified ? 4 : 0),
        height: size + (verified ? 4 : 0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            avatar,
            if (online)
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  width: size * 0.24,
                  height: size * 0.24,
                  decoration: BoxDecoration(
                    color: TravexColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: TravexColors.white, width: 2),
                  ),
                ),
              ),
            if (verified)
              Positioned(
                right: -1,
                top: -1,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: TravexColors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.verified_rounded,
                    size: size * 0.3,
                    color: TravexColors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
