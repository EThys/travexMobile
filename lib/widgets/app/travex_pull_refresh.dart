import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';

/// Indicateur compact, visible pendant le tirage puis pendant le rechargement.
class TravexRefreshMark extends StatelessWidget {
  final double progress;
  final bool refreshing;
  final bool dark;

  const TravexRefreshMark({
    super.key,
    required this.progress,
    required this.refreshing,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = dark ? TravexColors.white : TravexColors.primary;
    final visible = refreshing || progress > 0.04;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 120),
      opacity: visible ? 1 : 0,
      child: SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: color,
          value: refreshing ? null : progress.clamp(0.08, 1),
        ),
      ),
    );
  }
}

/// Tirage vers le bas pour actualiser, comme le fil TikTok.
class TravexPullRefresh extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final bool enabled;
  final bool dark;
  final double top;
  final double threshold;

  const TravexPullRefresh({
    super.key,
    required this.child,
    required this.onRefresh,
    this.enabled = true,
    this.dark = false,
    this.top = 12,
    this.threshold = 72,
  });

  @override
  State<TravexPullRefresh> createState() => _TravexPullRefreshState();
}

class _TravexPullRefreshState extends State<TravexPullRefresh>
    with SingleTickerProviderStateMixin {
  static const _maxPull = 128.0;

  double get _threshold => widget.threshold;

  late final AnimationController _snap;
  double _pull = 0;
  bool _refreshing = false;
  bool _bouncing = false;
  bool _armed = false;
  bool _snapping = false;
  bool _releasing = false;
  bool _pullScheduled = false;
  double _pendingPull = 0;

  @override
  void initState() {
    super.initState();
    _snap = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (!mounted || !_snapping) return;
        setState(() => _pull = _snap.value * _maxPull);
      });
  }

  @override
  void dispose() {
    _snap.dispose();
    super.dispose();
  }

  void _queuePull(double value) {
    _pendingPull = value.clamp(0.0, _maxPull);
    if (_pullScheduled) return;
    _pullScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pullScheduled = false;
      if (!mounted || _refreshing) return;
      _setPull(_pendingPull);
    });
  }

  void _setPull(double value) {
    final next = value.clamp(0.0, _maxPull);
    if ((next - _pull).abs() < 0.4 && next != 0 && next != _maxPull) return;
    final armed = next >= _threshold;
    if (armed && !_armed) HapticFeedback.selectionClick();
    _armed = armed;
    _snapping = false;
    _snap.stop();
    setState(() => _pull = next);
  }

  Future<void> _release() async {
    if (_refreshing || _releasing || !widget.enabled) {
      _armed = false;
      return;
    }
    _releasing = true;
    final distance = _pull > _pendingPull ? _pull : _pendingPull;
    try {
      if (distance < _threshold) {
        _armed = false;
        _bouncing = false;
        _pendingPull = 0;
        await _animatePull(0);
        return;
      }
      _pull = distance;
      await _refresh();
    } finally {
      _releasing = false;
    }
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _refreshing = true;
      _armed = false;
      if (!_bouncing) _pull = 56;
    });
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() {
          _refreshing = false;
          _bouncing = false;
        });
        await _animatePull(0);
      }
    }
  }

  Future<void> _animatePull(double target) async {
    _snapping = true;
    _snap.value = (_pull / _maxPull).clamp(0.0, 1.0);
    await _snap.animateTo(
      (target / _maxPull).clamp(0.0, 1.0),
      curve: Curves.easeOutCubic,
    );
    _snapping = false;
    if (mounted && target == 0) setState(() => _pull = 0);
  }

  bool _onScroll(ScrollNotification notification) {
    if (!widget.enabled ||
        _refreshing ||
        notification.metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification.depth != 0) return false;

    final metrics = notification.metrics;
    if (notification is ScrollUpdateNotification) {
      if (metrics.pixels < metrics.minScrollExtent) {
        _bouncing = true;
        _queuePull(metrics.minScrollExtent - metrics.pixels);
      } else if (_bouncing &&
          metrics.pixels >= metrics.minScrollExtent &&
          !_refreshing) {
        _release();
      }
    } else if (notification is OverscrollNotification) {
      if (metrics.pixels <= metrics.minScrollExtent &&
          notification.overscroll < 0) {
        _bouncing = false;
        _queuePull(_pendingPull - notification.overscroll);
      }
    } else if (notification is ScrollEndNotification) {
      _release();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final shift = _bouncing ? 0.0 : _pull;
    final progress = (_pull / _threshold).clamp(0.0, 1.0);
    return NotificationListener<OverscrollIndicatorNotification>(
      onNotification: (notification) {
        notification.disallowIndicator();
        return true;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          children: [
            Transform.translate(
              offset: Offset(0, shift),
              child: widget.child,
            ),
            Positioned(
              top: widget.top,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: TravexRefreshMark(
                    progress: progress,
                    refreshing: _refreshing,
                    dark: widget.dark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
