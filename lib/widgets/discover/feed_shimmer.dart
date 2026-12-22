import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/widgets/app/travex_dock_inset.dart';

/// Squelette plein écran du fil Pour vous, dans l’esprit TikTok.
class FeedShimmer extends StatefulWidget {
  const FeedShimmer({super.key});

  @override
  State<FeedShimmer> createState() => _FeedShimmerState();
}

class _FeedShimmerState extends State<FeedShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = travexDockScrollInset(context);
    return ColoredBox(
      color: TravexColors.primaryDark,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              _block(radius: 0),
              Positioned(
                right: 14,
                bottom: bottom + 168,
                child: Column(
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      _circle(46),
                      const SizedBox(height: 18),
                    ],
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 88,
                bottom: bottom + 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _circle(36),
                        const SizedBox(width: 10),
                        _bar(width: 128, height: 14),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _bar(width: 168, height: 22),
                    const SizedBox(height: 8),
                    _bar(width: 112, height: 12),
                    const SizedBox(height: 10),
                    _bar(width: 92, height: 20),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _bar(height: 46, radius: 16)),
                        const SizedBox(width: 10),
                        Expanded(child: _bar(height: 46, radius: 16)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _circle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: _shine(),
      ),
    );
  }

  Widget _bar({
    double width = double.infinity,
    required double height,
    double radius = 10,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: _shine(),
      ),
    );
  }

  Widget _block({required double radius}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: _shine(deep: true),
      ),
    );
  }

  LinearGradient _shine({bool deep = false}) {
    final t = _pulse.value;
    final base = deep ? const Color(0xFF161433) : const Color(0xFF2A2758);
    final glow = deep ? const Color(0xFF24214A) : const Color(0xFF3B3870);
    return LinearGradient(
      begin: Alignment(-1.4 + 2.8 * t, -0.2),
      end: Alignment(-0.2 + 2.8 * t, 0.2),
      colors: [base, glow, base],
    );
  }
}
