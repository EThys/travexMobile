import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';

class AppSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final double radius;

  const AppSkeleton({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = 12,
  });

  factory AppSkeleton.circle({double size = 48}) => AppSkeleton(
        width: size,
        height: size,
        radius: size / 2,
      );

  factory AppSkeleton.line({
    double width = double.infinity,
    double height = 14,
  }) =>
      AppSkeleton(width: width, height: height, radius: 8);

  factory AppSkeleton.card({
    double width = double.infinity,
    double height = 120,
  }) =>
      AppSkeleton(width: width, height: height, radius: 18);

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TravexScheme.of(context);
    final shine = Color.lerp(colors.card, colors.text, 0.14) ?? colors.line;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.2 + 2.4 * _c.value, 0),
              end: Alignment(-0.2 + 2.4 * _c.value, 0),
              colors: [
                colors.card,
                shine,
                colors.card,
              ],
            ),
          ),
        );
      },
    );
  }
}

class AppProductCardSkeleton extends StatelessWidget {
  const AppProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: AppSkeleton.card()),
        const SizedBox(height: 10),
        AppSkeleton.line(height: 12),
        const SizedBox(height: 8),
        AppSkeleton.line(width: 80, height: 12),
      ],
    );
  }
}
