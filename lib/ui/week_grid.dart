import 'package:flutter/material.dart';

import '../models/models.dart';
import 'palette.dart';

/// Draws a schedule as a weekly calendar: days across the top, hours down
/// the side, and one colored block per class meeting.
class WeekGrid extends StatelessWidget {
  final List<Pick> picks;
  const WeekGrid({super.key, required this.picks});

  static const double hourHeight = 60;
  static const double timeColumnWidth = 52;
  static const double headerHeight = 32;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Always show Mon–Fri; show Saturday only if a class meets on it.
    final usesSat = picks.any((p) => p.section.days.contains(Day.sat));
    final days = Day.values.where((d) => d != Day.sat || usesSat).toList();

    // Visible hours: from the earliest class to the latest (at least 8–17).
    var firstHour = 8, lastHour = 17;
    for (final p in picks) {
      if (p.section.start ~/ 60 < firstHour) firstHour = p.section.start ~/ 60;
      final endHour = (p.section.end + 59) ~/ 60;
      if (endHour > lastHour) lastHour = endHour;
    }
    final hours = lastHour - firstHour;
    final gridHeight = hours * hourHeight;

    return LayoutBuilder(builder: (context, constraints) {
      final dayWidth = (constraints.maxWidth - timeColumnWidth) / days.length;
      final compact = dayWidth < 90;

      double top(int minutes) => (minutes - firstHour * 60) / 60 * hourHeight;

      return SizedBox(
        height: headerHeight + gridHeight,
        child: Stack(
          children: [
            // Day names.
            for (var i = 0; i < days.length; i++)
              Positioned(
                left: timeColumnWidth + i * dayWidth,
                width: dayWidth,
                top: 0,
                height: headerHeight,
                child: Center(
                  child: Text(days[i].short,
                      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                ),
              ),
            // Hour lines and labels.
            for (var h = 0; h <= hours; h++) ...[
              Positioned(
                left: timeColumnWidth,
                right: 0,
                top: headerHeight + h * hourHeight,
                child: Divider(height: 1, color: scheme.outlineVariant),
              ),
              Positioned(
                left: 0,
                width: timeColumnWidth - 6,
                top: headerHeight + h * hourHeight - 7,
                child: Text(
                  formatTime((firstHour + h) * 60).replaceAll(':00', ''),
                  textAlign: TextAlign.right,
                  style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
            // Vertical day separators.
            for (var i = 0; i <= days.length; i++)
              Positioned(
                left: timeColumnWidth + i * dayWidth,
                top: headerHeight,
                height: gridHeight,
                child: VerticalDivider(width: 1, color: scheme.outlineVariant),
              ),
            // Class blocks.
            for (final p in picks)
              for (final d in p.section.days)
                if (days.contains(d))
                  Positioned(
                    left: timeColumnWidth + days.indexOf(d) * dayWidth + 2,
                    width: dayWidth - 4,
                    top: headerHeight + top(p.section.start) + 1,
                    height: p.section.duration / 60 * hourHeight - 2,
                    child: _ClassBlock(pick: p, compact: compact),
                  ),
          ],
        ),
      );
    });
  }
}

class _ClassBlock extends StatelessWidget {
  final Pick pick;
  final bool compact;
  const _ClassBlock({required this.pick, required this.compact});

  @override
  Widget build(BuildContext context) {
    final color = courseColor(pick.course.colorIndex);
    final s = pick.section;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? Colors.white : Color.lerp(color, Colors.black, 0.45)!;

    return Tooltip(
      message: '${pick.course.code} – ${pick.course.name}\n'
          'Section ${s.label} · ${s.instructor}\n${s.timeText}',
      child: Material(
        color: color.withValues(alpha: dark ? 0.35 : 0.16),
        borderRadius: BorderRadius.circular(6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showDetails(context),
          child: Container(
            decoration: BoxDecoration(border: Border(left: BorderSide(color: color, width: 4))),
            padding: const EdgeInsets.fromLTRB(5, 3, 3, 3),
            // Short blocks (50-minute classes) only have room for two lines,
            // so the instructor line is shown only when there is space.
            child: LayoutBuilder(builder: (context, box) {
              final roomy = !compact && box.maxHeight >= 54;
              TextStyle style(double size, [FontWeight? w]) =>
                  TextStyle(fontSize: size, height: 1.2, fontWeight: w, color: textColor);
              return ClipRect(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // On phones the code wraps ("CSCI" / "250") instead of
                    // being cut off.
                    Text(pick.course.code,
                        maxLines: compact ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: style(compact ? 10 : 12, FontWeight.w700)),
                    if (roomy)
                      Text('${s.label} · ${s.instructor}',
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: style(11)),
                    Text(
                        compact
                            ? formatTime(s.start).replaceAll(' ', '')
                            : roomy
                                ? s.timeText
                                : '${s.label} · ${formatTime(s.start)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style(compact ? 9 : 10)),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context) {
    final s = pick.section;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pick.course.code, style: Theme.of(ctx).textTheme.headlineSmall),
            Text(pick.course.name, style: Theme.of(ctx).textTheme.bodyLarge),
            const SizedBox(height: 16),
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.tag),
                title: Text('Section ${s.label}')),
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(s.instructor)),
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text((s.days.toList()..sort((a, b) => a.index - b.index))
                    .map((d) => d.short)
                    .join(', '))),
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule),
                title: Text(s.timeText)),
          ],
        ),
      ),
    );
  }
}
