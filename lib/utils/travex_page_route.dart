import 'package:flutter/material.dart';

/// La page entre par la droite et ressort par la droite.
class TravexPageRoute<T> extends PageRouteBuilder<T> {
  TravexPageRoute({
    required WidgetBuilder builder,
    super.settings,
  }) : super(
          pageBuilder: (context, animation, secondary) => builder(context),
          transitionDuration: const Duration(milliseconds: 360),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondary, child) {
            return travexPageTransition(animation, secondary, child);
          },
        );
}

class TravexPageTransitionsBuilder extends PageTransitionsBuilder {
  const TravexPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return travexPageTransition(animation, secondaryAnimation, child);
  }
}

/// Glissement horizontal opaque. La page du dessous recule légèrement.
Widget travexPageTransition(
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final incoming = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  final outgoing = CurvedAnimation(
    parent: secondaryAnimation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  return SlideTransition(
    position: Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.22, 0),
    ).animate(outgoing),
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(incoming),
      child: child,
    ),
  );
}
