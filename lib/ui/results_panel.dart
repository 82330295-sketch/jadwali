import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import 'palette.dart';
import 'week_grid.dart';

/// Step 3: shows the ranked schedules, or explains why none exist.
class ResultsPanel extends StatelessWidget {
  final AppState state;
  const ResultsPanel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final result = state.result;

    if (result == null) return const _Placeholder();
    if (result.emptyCourses.isNotEmpty) return _EmptyCoursesError(result.emptyCourses);
    if (state.shown.isEmpty) return _ConflictView(state: state);

    // Left / right arrow keys move between schedules.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): state.next,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): state.previous,
      },
      child: Focus(
        autofocus: true,
        child: _ScheduleView(state: state),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Before generating
// ---------------------------------------------------------------------------

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_view_week, size: 72, color: theme.colorScheme.primary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text('Your schedules will appear here', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Add courses, set your preferences, then press "Generate schedules".\n'
              'Jadwali finds every combination with no time conflict and ranks them out of 100.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCoursesError extends StatelessWidget {
  final List<Course> courses;
  const _EmptyCoursesError(this.courses);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _MessageCard(
          icon: Icons.error_outline,
          title: 'Some courses have no sections',
          body: 'Add at least one section to: ${courses.map((c) => c.code).join(', ')}.',
          error: true,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// No schedule possible
// ---------------------------------------------------------------------------

class _ConflictView extends StatelessWidget {
  final AppState state;
  const _ConflictView({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = state.result!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _MessageCard(
          icon: Icons.event_busy,
          title: 'No conflict-free schedule',
          body: result.conflicts.isEmpty
              ? 'Every pair of courses can fit, but no combination fits all of them at once.'
              : 'These courses clash in every one of their sections:',
          error: true,
        ),
        for (final c in result.conflicts)
          Card.outlined(
            margin: const EdgeInsets.only(top: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(child: _CourseChip(c.a)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.flash_on, color: theme.colorScheme.error),
                  ),
                  Expanded(child: _CourseChip(c.b)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 24),
        Text('Alternatives', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('Drop one course to get a working schedule:',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        if (result.alternatives.isEmpty)
          const Text('No alternative found by dropping a single course.')
        else
          for (final alt in result.alternatives)
            Card.outlined(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: _ScoreBadge(score: alt.schedules.first.score, size: 44),
                title: Text('Without ${alt.dropped.code}'),
                subtitle: Text('${alt.schedules.length} '
                    '${alt.schedules.length == 1 ? 'schedule' : 'schedules'} · best score ${alt.schedules.first.score}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => state.showAlternative(alt),
              ),
            ),
      ],
    );
  }
}

class _CourseChip extends StatelessWidget {
  final Course course;
  const _CourseChip(this.course);

  @override
  Widget build(BuildContext context) {
    final color = courseColor(course.colorIndex);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(course.code, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(course.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// A schedule
// ---------------------------------------------------------------------------

class _ScheduleView extends StatelessWidget {
  final AppState state;
  const _ScheduleView({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final schedule = state.current!;
    final total = state.shown.length;
    final truncated = state.alternative == null && (state.result?.truncated ?? false);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.alternative != null)
          Card(
            color: theme.colorScheme.tertiaryContainer,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: Text('Alternative: without ${state.alternative!.dropped.code}'),
              subtitle: const Text('Not all your courses fit together'),
              trailing: TextButton(onPressed: state.backToConflicts, child: const Text('Back')),
            ),
          ),
        _Header(state: state, schedule: schedule, total: total),
        if (truncated)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Showing the first $total combinations (limit reached).',
                style: theme.textTheme.bodySmall),
          ),
        const SizedBox(height: 12),
        _Breakdown(schedule: schedule, prefs: state.prefs),
        const SizedBox(height: 12),
        Card.outlined(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 12, 12),
            child: WeekGrid(picks: schedule.picks),
          ),
        ),
        const SizedBox(height: 12),
        Card.outlined(
          child: Column(
            children: [
              for (final p in schedule.picks)
                ListTile(
                  leading: CircleAvatar(
                    radius: 8,
                    backgroundColor: courseColor(p.course.colorIndex),
                  ),
                  title: Text('${p.course.code} · Section ${p.section.label}'),
                  subtitle: Text('${p.course.name}\n${p.section.instructor}'),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(p.section.daysText, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(p.section.timeText, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final AppState state;
  final Schedule schedule;
  final int total;
  const _Header({required this.state, required this.schedule, required this.total});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gapsHours = schedule.gapMinutes / 60;
    return Row(
      children: [
        _ScoreBadge(score: schedule.score, size: 64),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.index == 0 ? 'Best schedule' : 'Schedule ${state.index + 1}',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '${state.index + 1} of $total · ${schedule.dayCount} days · '
                '${gapsHours == 0 ? 'no gaps' : '${gapsHours.toStringAsFixed(gapsHours % 1 == 0 ? 0 : 1)} h gaps/week'}',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Previous (←)',
          onPressed: state.index > 0 ? state.previous : null,
          icon: const Icon(Icons.arrow_back),
        ),
        const SizedBox(width: 6),
        IconButton.filledTonal(
          tooltip: 'Next (→)',
          onPressed: state.index < total - 1 ? state.next : null,
          icon: const Icon(Icons.arrow_forward),
        ),
      ],
    );
  }
}

/// Small chips showing how each preference contributed to the score.
class _Breakdown extends StatelessWidget {
  final Schedule schedule;
  final Preferences prefs;
  const _Breakdown({required this.schedule, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final b = schedule.breakdown;
    final items = <(IconData, String, double)>[
      if (b.time != null)
        (prefs.time == TimePreference.morning ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined,
            prefs.time == TimePreference.morning ? 'Morning' : 'Evening', b.time!),
      if (b.instructors != null) (Icons.person_outline, 'Instructors', b.instructors!),
      if (b.days != null) (Icons.event_available, 'Max ${prefs.maxDays} days', b.days!),
      if (b.gaps != null) (Icons.compress, 'Few gaps', b.gaps!),
    ];

    if (items.isEmpty) {
      return Text(
        'No preferences set — every schedule scores 100. Ranked by fewest days, then fewest gaps.',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (icon, label, value) in items)
          Chip(
            avatar: Icon(icon, size: 16),
            label: Text('$label  ${(value * 100).round()}%'),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  final int score;
  final double size;
  const _ScoreBadge({required this.score, required this.size});

  Color _color() {
    if (score >= 80) return const Color(0xFF2E7D32);
    if (score >= 50) return const Color(0xFFF9A825);
    return const Color(0xFFC62828);
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: score / 100,
              strokeWidth: size / 10,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
          Text('$score',
              style: TextStyle(fontSize: size * 0.32, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final bool error;
  const _MessageCard({required this.icon, required this.title, required this.body, this.error = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: error ? scheme.errorContainer : scheme.secondaryContainer,
      child: ListTile(
        leading: Icon(icon, color: error ? scheme.onErrorContainer : scheme.onSecondaryContainer),
        title: Text(title,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: error ? scheme.onErrorContainer : scheme.onSecondaryContainer)),
        subtitle: Text(body,
            style: TextStyle(color: error ? scheme.onErrorContainer : scheme.onSecondaryContainer)),
      ),
    );
  }
}
