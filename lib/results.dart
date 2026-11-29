/*
Widgets that show the result of "Generate schedules":
  - ScheduleView: the score, arrows to move between the schedules, how the
    score was calculated, the weekly grid and the list of chosen sections
  - ClashView: shown when no schedule works. It names the courses that clash
    and lists the alternatives (the schedules you get by dropping one course)
 */

import 'package:flutter/material.dart';
import 'scheduler.dart';
import 'schedule_grid.dart';

// green for a good score, orange for a medium score, red for a low score
Color scoreColor(int score) {
  if (score >= 80) return Colors.green.shade700;
  if (score >= 50) return Colors.orange.shade700;
  return Colors.red.shade700;
}

// round badge with the score inside
Widget scoreBadge(int score, double radius) {
  return CircleAvatar(
    radius: radius,
    backgroundColor: scoreColor(score),
    child: Text('$score',
        style: TextStyle(
            color: Colors.white, fontSize: radius * 0.7, fontWeight: FontWeight.bold)),
  );
}

// ---------------------------------------------------------------------------
// ScheduleView: one schedule from the list
// ---------------------------------------------------------------------------
class ScheduleView extends StatelessWidget {
  const ScheduleView({
    required this.schedules,
    required this.index,
    required this.previous,
    required this.next,
    required this.alternative,
    required this.backToClashes,
    super.key,
  });
  final List<Schedule> schedules;
  final int index; // position of the schedule shown, starting at 0
  final Function() previous;
  final Function() next;
  final Alternative? alternative; // not null when showing an alternative
  final Function() backToClashes;

  @override
  Widget build(BuildContext context) {
    Schedule schedule = schedules[index];
    double gapHours = schedule.gapMinutes() / 60;
    String gapText = gapHours == 0 ? 'no gaps' : '${gapHours.toStringAsFixed(1)} h of gaps';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // banner shown only when the student opened an alternative
        if (alternative != null)
          Card(
            color: Colors.orange.shade50,
            child: ListTile(
              leading: const Icon(Icons.swap_horiz, color: Colors.orange),
              title: Text('Without ${alternative!.dropped.code}'),
              subtitle: const Text('Not all your courses fit together'),
              trailing: TextButton(onPressed: backToClashes, child: const Text('Back')),
            ),
          ),

        // score, title and arrows
        Row(
          children: [
            scoreBadge(schedule.score, 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(index == 0 ? 'Best schedule' : 'Schedule ${index + 1}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('${index + 1} of ${schedules.length} · '
                      '${schedule.dayCount()} days · $gapText',
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            Tooltip(
              message: 'Previous schedule',
              child: IconButton(
                // null disables the button on the first schedule
                onPressed: index > 0 ? previous : null,
                icon: const Icon(Icons.arrow_back_ios_new),
              ),
            ),
            Tooltip(
              message: 'Next schedule',
              child: IconButton(
                onPressed: index < schedules.length - 1 ? next : null,
                icon: const Icon(Icons.arrow_forward_ios),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // how the score was calculated
        Text(
          schedule.details.isEmpty
              ? 'No preferences chosen, so every schedule scores 100.'
              : schedule.details.join('   •   '),
          style: TextStyle(color: Colors.grey.shade700),
        ),
        const SizedBox(height: 8),

        // the weekly grid
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 10, 12),
            child: ScheduleGrid(schedule: schedule),
          ),
        ),

        // the chosen sections, one row per course
        Card(
          child: Column(
            children: [
              for (Choice c in schedule.choices)
                ListTile(
                  leading: CircleAvatar(radius: 9, backgroundColor: c.course.color),
                  title: Text('${c.course.code} · Section ${c.section.label}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${c.course.name} · ${c.section.doctor}\n'
                      '${c.section.daysText()}  ${c.section.timeText()}'),
                  isThreeLine: true,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// ClashView: no schedule works
// ---------------------------------------------------------------------------
class ClashView extends StatelessWidget {
  const ClashView({
    required this.clashes,
    required this.alternatives,
    required this.showAlternative,
    super.key,
  });
  final List<Clash> clashes;
  final List<Alternative> alternatives;
  final Function(Alternative) showAlternative;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: Colors.red.shade50,
          child: ListTile(
            leading: Icon(Icons.event_busy, color: Colors.red.shade700),
            title: Text('No conflict-free schedule',
                style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold)),
            subtitle: Text(clashes.isEmpty
                ? 'Every two courses can fit, but not all of them together.'
                : 'These courses clash in every one of their sections:'),
          ),
        ),
        // one card for each pair of clashing courses
        for (Clash clash in clashes)
          Card(
            child: ListTile(
              leading: Icon(Icons.flash_on, color: Colors.red.shade700),
              title: Text('${clash.first.code}   ✕   ${clash.second.code}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${clash.first.name} and ${clash.second.name}'),
            ),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 16, 4, 4),
          child: Text('Try instead',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        if (alternatives.isEmpty)
          const Text('No alternative found by dropping one course.'),
        // one card for each alternative; tapping it shows its schedules
        for (Alternative alt in alternatives)
          Card(
            child: ListTile(
              leading: scoreBadge(alt.schedules[0].score, 20),
              title: Text('Without ${alt.dropped.code}'),
              subtitle: Text('${alt.schedules.length} schedules · '
                  'best score ${alt.schedules[0].score}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                showAlternative(alt);
              },
            ),
          ),
      ],
    );
  }
}
