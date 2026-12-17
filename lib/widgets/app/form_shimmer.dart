import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:travex/theme/travex_colors.dart';

/// Squelette des formulaires en cours de chargement.
class FormShimmer extends StatelessWidget {
  final int lines;

  const FormShimmer({super.key, this.lines = 6});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE7E9EE),
      highlightColor: TravexColors.white,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
        children: [
          _bar(width: 180, height: 28),
          const SizedBox(height: 10),
          _bar(width: 240, height: 14),
          const SizedBox(height: 28),
          for (var i = 0; i < lines; i++) ...[
            _bar(height: 18),
            const SizedBox(height: 22),
          ],
          const SizedBox(height: 12),
          _bar(height: 52),
        ],
      ),
    );
  }

  Widget _bar({double? width, required double height}) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: TravexColors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

/// Squelette de la liste d'adresses.
class AddressCardsShimmer extends StatelessWidget {
  const AddressCardsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE7E9EE),
      highlightColor: TravexColors.white,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          for (var i = 0; i < 3; i++) ...[
            Container(
              height: 148,
              decoration: BoxDecoration(
                color: TravexColors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
