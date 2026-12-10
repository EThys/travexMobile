import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

class TrackingEvent {
  final String title;
  final String? subtitle;
  final DateTime at;
  final bool completed;
  final bool current;
  final IconData? icon;

  const TrackingEvent({
    required this.title,
    this.subtitle,
    required this.at,
    this.completed = false,
    this.current = false,
    this.icon,
  });
}

class TrackingTimeline extends StatelessWidget {
  final List<TrackingEvent> events;
  final String title;

  const TrackingTimeline({
    super.key,
    required this.events,
    this.title = 'Suivi du colis',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TravexColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TravexColors.border.withValues(alpha: 0.85)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TravexTypography.style(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(events.length, (i) {
            final e = events[i];
            final isLast = i == events.length - 1;
            final active = e.completed || e.current;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: e.current
                              ? TravexColors.primary
                              : e.completed
                                  ? TravexColors.primaryDark
                                  : TravexColors.surface,
                          border: Border.all(
                            color: active
                                ? Colors.transparent
                                : TravexColors.border,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          e.icon ??
                              (e.completed
                                  ? Icons.check_rounded
                                  : Icons.circle),
                          size: e.completed || e.current ? 13 : 8,
                          color: active
                              ? TravexColors.white
                              : TravexColors.textMuted,
                        ),
                      ),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 42,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: e.completed
                              ? TravexColors.primaryDark.withValues(alpha: 0.35)
                              : TravexColors.border,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.title,
                          style: TravexTypography.style(
                            fontSize: 14,
                            fontWeight:
                                e.current ? FontWeight.w800 : FontWeight.w700,
                            color: e.current
                                ? TravexColors.primaryDark
                                : TravexColors.textMain,
                          ),
                        ),
                        if (e.subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            e.subtitle!,
                            style: TravexTypography.style(
                              fontSize: 12,
                              color: TravexColors.textMuted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          _fmt(e.at),
                          style: TravexTypography.style(
                            fontSize: 11,
                            color: TravexColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  String _fmt(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} · $hh:$min';
  }
}
