import '../models/models.dart';

/// The core logic of Jadwali:
///  1. [generate] builds every conflict-free combination of sections
///     (one section per course) using backtracking.
///  2. [score] rates each schedule from 0 to 100 based on the preferences.
///  3. When nothing fits, [findConflicts] explains why, and alternatives are
///     built by dropping one course at a time.
class Scheduler {
  /// Safety cap so a huge input can't freeze the app.
  static const int maxResults = 5000;

  // Weights of each preference in the final score (they add up to 100).
  static const double timeWeight = 30;
  static const double instructorWeight = 30;
  static const double daysWeight = 20;
  static const double gapsWeight = 20;

  // Times used by the morning / evening preference.
  static const int noon = 12 * 60;
  static const int twoPm = 14 * 60;

  /// Weekly gap time that counts as "the worst" for the gaps score (10 h).
  static const int maxWeeklyGap = 600;

  GenerationResult generate(List<Course> courses, Preferences prefs) {
    if (courses.isEmpty) return const GenerationResult(schedules: []);

    final emptyCourses = courses.where((c) => c.sections.isEmpty).toList();
    if (emptyCourses.isNotEmpty) {
      return GenerationResult(schedules: [], emptyCourses: emptyCourses);
    }

    final combos = <List<Pick>>[];
    final truncated = _search(courses, prefs, combos);
    final schedules = _rank(combos, courses, prefs);

    if (schedules.isNotEmpty) {
      return GenerationResult(schedules: schedules, truncated: truncated);
    }

    // No schedule works: explain why and suggest alternatives.
    return GenerationResult(
      schedules: [],
      conflicts: findConflicts(courses),
      alternatives: _alternatives(courses, prefs),
    );
  }

  /// Backtracking search. Returns true if it stopped early at [maxResults].
  bool _search(List<Course> courses, Preferences prefs, List<List<Pick>> out) {
    // Courses with fewer sections first: dead ends are found sooner.
    final ordered = [...courses]
      ..sort((a, b) => a.sections.length - b.sections.length);
    final current = <Pick>[];
    var truncated = false;

    void step(int i) {
      if (truncated) return;
      if (i == ordered.length) {
        if (out.length >= maxResults) {
          truncated = true;
          return;
        }
        out.add(List.of(current));
        return;
      }
      final course = ordered[i];
      for (final section in course.sections) {
        // Only continue if this section fits with everything chosen so far.
        final fits = current.every((p) => !p.section.conflictsWith(section));
        if (!fits) continue;
        current.add(Pick(course, section));
        step(i + 1);
        current.removeLast();
      }
    }

    step(0);
    return truncated;
  }

  /// Scores every combination and sorts best first. Ties are broken by fewer
  /// days on campus, then by less waiting time between classes.
  List<Schedule> _rank(
      List<List<Pick>> combos, List<Course> courses, Preferences prefs) {
    final order = {for (var i = 0; i < courses.length; i++) courses[i]: i};
    final schedules = combos.map((picks) {
      // Show courses in the order the user entered them.
      picks.sort((a, b) => order[a.course]! - order[b.course]!);
      return score(picks, prefs);
    }).toList();

    schedules.sort((a, b) {
      if (a.score != b.score) return b.score - a.score;
      if (a.dayCount != b.dayCount) return a.dayCount - b.dayCount;
      return a.gapMinutes - b.gapMinutes;
    });
    return schedules;
  }

  /// Rates one schedule from 0 to 100.
  ///
  /// Each active preference gives a value between 0 and 1. The final score is
  /// the weighted average of the active ones, so if the student only cares
  /// about mornings, the time preference counts for the full 100.
  Schedule score(List<Pick> picks, Preferences prefs) {
    final days = activeDays(picks);
    final gaps = gapMinutes(picks);

    final timePart = prefs.time == TimePreference.any
        ? null
        : picks.map((p) => _timeFit(p.section, prefs.time)).reduce((a, b) => a + b) /
            picks.length;

    final instructorPart = _instructorFit(picks, prefs.preferredInstructors);

    double? daysPart;
    if (prefs.maxDays != null) {
      final extra = days.length - prefs.maxDays!;
      // Within the limit = full marks; each extra day costs half.
      daysPart = extra <= 0 ? 1.0 : (1 - 0.5 * extra).clamp(0.0, 1.0);
    }

    final gapsPart = prefs.minimizeGaps
        ? 1 - (gaps.clamp(0, maxWeeklyGap) / maxWeeklyGap)
        : null;

    var total = 0.0;
    var weightSum = 0.0;
    void add(double? value, double weight) {
      if (value == null) return;
      total += value * weight;
      weightSum += weight;
    }

    add(timePart, timeWeight);
    add(instructorPart, instructorWeight);
    add(daysPart, daysWeight);
    add(gapsPart, gapsWeight);

    final finalScore = weightSum == 0 ? 100 : (total / weightSum * 100).round();

    return Schedule(
      picks: picks,
      score: finalScore,
      breakdown: ScoreBreakdown(
        time: timePart,
        instructors: instructorPart,
        days: daysPart,
        gaps: gapsPart,
      ),
      dayCount: days.length,
      gapMinutes: gaps,
    );
  }

  /// 1.0 if the section is fully in the preferred part of the day,
  /// 0.5 if it is around midday, 0.0 if it is in the opposite part.
  double _timeFit(Section s, TimePreference pref) {
    switch (pref) {
      case TimePreference.morning:
        if (s.start < noon) return 1.0;
        if (s.start < twoPm) return 0.5;
        return 0.0;
      case TimePreference.evening:
        if (s.start >= twoPm) return 1.0;
        if (s.start >= noon) return 0.5;
        return 0.0;
      case TimePreference.any:
        return 1.0;
    }
  }

  /// Share of courses taught by a preferred instructor, counting only the
  /// courses where a preferred instructor was actually available.
  double? _instructorFit(List<Pick> picks, Set<String> preferred) {
    if (preferred.isEmpty) return null;
    final relevant = picks.where(
        (p) => p.course.sections.any((s) => preferred.contains(s.instructor)));
    if (relevant.isEmpty) return null;
    final matched =
        relevant.where((p) => preferred.contains(p.section.instructor)).length;
    return matched / relevant.length;
  }

  /// The days on which the student has at least one class.
  static Set<Day> activeDays(List<Pick> picks) =>
      {for (final p in picks) ...p.section.days};

  /// Total waiting time between classes across the week, in minutes.
  static int gapMinutes(List<Pick> picks) {
    var total = 0;
    for (final day in Day.values) {
      final today = picks.where((p) => p.section.days.contains(day)).toList()
        ..sort((a, b) => a.section.start - b.section.start);
      for (var i = 1; i < today.length; i++) {
        final gap = today[i].section.start - today[i - 1].section.end;
        if (gap > 0) total += gap;
      }
    }
    return total;
  }

  /// Pairs of courses where every section of one overlaps every section of
  /// the other, so the two can never be taken together.
  List<CourseConflict> findConflicts(List<Course> courses) {
    final result = <CourseConflict>[];
    for (var i = 0; i < courses.length; i++) {
      for (var j = i + 1; j < courses.length; j++) {
        final a = courses[i], b = courses[j];
        final alwaysClash = a.sections
            .every((sa) => b.sections.every((sb) => sa.conflictsWith(sb)));
        if (alwaysClash) result.add(CourseConflict(a, b));
      }
    }
    return result;
  }

  /// For each course, try generating without it. Only keeps the options that
  /// actually produce schedules, best first.
  List<Alternative> _alternatives(List<Course> courses, Preferences prefs) {
    if (courses.length < 2) return [];
    final result = <Alternative>[];
    for (final drop in courses) {
      final rest = courses.where((c) => c != drop).toList();
      final combos = <List<Pick>>[];
      _search(rest, prefs, combos);
      final ranked = _rank(combos, rest, prefs);
      if (ranked.isNotEmpty) result.add(Alternative(drop, ranked));
    }
    result.sort((a, b) => b.schedules.first.score - a.schedules.first.score);
    return result;
  }
}
