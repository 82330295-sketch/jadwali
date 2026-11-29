/// Data models used across Jadwali.
///
/// Times are stored as "minutes since midnight" (e.g. 8:30 AM = 510) so that
/// comparing and subtracting times is simple integer math.
library;

enum Day { mon, tue, wed, thu, fri, sat }

extension DayLabel on Day {
  String get short => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][index];
  String get letter => const ['M', 'T', 'W', 'R', 'F', 'S'][index];
}

/// Formats minutes-since-midnight as "8:30 AM".
String formatTime(int minutes) {
  final h24 = minutes ~/ 60;
  final m = minutes % 60;
  final suffix = h24 < 12 ? 'AM' : 'PM';
  final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  return '$h12:${m.toString().padLeft(2, '0')} $suffix';
}

/// One offering of a course: who teaches it, on which days, and when.
class Section {
  final String label; // e.g. "A", "B", "01"
  final String instructor;
  final Set<Day> days;
  final int start; // minutes since midnight
  final int end; // minutes since midnight

  const Section({
    required this.label,
    required this.instructor,
    required this.days,
    required this.start,
    required this.end,
  });

  int get duration => end - start;

  String get daysText =>
      (days.toList()..sort((a, b) => a.index - b.index)).map((d) => d.letter).join();

  String get timeText => '${formatTime(start)} – ${formatTime(end)}';

  /// Two sections conflict when they share at least one day and their time
  /// ranges overlap. Back-to-back classes (one ends at 9:15, next starts at
  /// 9:15) do NOT conflict.
  bool conflictsWith(Section other) {
    final shareDay = days.any(other.days.contains);
    if (!shareDay) return false;
    return start < other.end && other.start < end;
  }
}

class Course {
  final String code; // e.g. "CSCI 250"
  final String name; // e.g. "Data Structures"
  final List<Section> sections;
  final int colorIndex; // picks a color from the palette in the UI

  Course({
    required this.code,
    required this.name,
    List<Section>? sections,
    this.colorIndex = 0,
  }) : sections = sections ?? [];
}

/// A course paired with the section chosen for it in a schedule.
class Pick {
  final Course course;
  final Section section;
  const Pick(this.course, this.section);
}

enum TimePreference { any, morning, evening }

class Preferences {
  final TimePreference time;
  final Set<String> preferredInstructors;
  final int? maxDays; // null = no limit
  final bool minimizeGaps;

  const Preferences({
    this.time = TimePreference.any,
    this.preferredInstructors = const {},
    this.maxDays,
    this.minimizeGaps = false,
  });

  Preferences copyWith({
    TimePreference? time,
    Set<String>? preferredInstructors,
    int? maxDays,
    bool clearMaxDays = false,
    bool? minimizeGaps,
  }) {
    return Preferences(
      time: time ?? this.time,
      preferredInstructors: preferredInstructors ?? this.preferredInstructors,
      maxDays: clearMaxDays ? null : (maxDays ?? this.maxDays),
      minimizeGaps: minimizeGaps ?? this.minimizeGaps,
    );
  }
}

/// How a schedule earned its score. Each part is between 0 and 1, or null
/// when that preference is not active.
class ScoreBreakdown {
  final double? time;
  final double? instructors;
  final double? days;
  final double? gaps;
  const ScoreBreakdown({this.time, this.instructors, this.days, this.gaps});
}

/// A complete, conflict-free schedule (one section per course).
class Schedule {
  final List<Pick> picks;
  final int score; // 0 – 100
  final ScoreBreakdown breakdown;
  final int dayCount;
  final int gapMinutes;

  const Schedule({
    required this.picks,
    required this.score,
    required this.breakdown,
    required this.dayCount,
    required this.gapMinutes,
  });
}

/// Two courses that can never be taken together: every section of one
/// overlaps every section of the other.
class CourseConflict {
  final Course a;
  final Course b;
  const CourseConflict(this.a, this.b);
}

/// When the full set of courses can't fit, the best schedule you could get
/// by dropping one course.
class Alternative {
  final Course dropped;
  final List<Schedule> schedules;
  const Alternative(this.dropped, this.schedules);
}

/// Everything the generator returns to the UI.
class GenerationResult {
  final List<Schedule> schedules;
  final List<CourseConflict> conflicts;
  final List<Course> emptyCourses; // courses with no sections at all
  final List<Alternative> alternatives;
  final bool truncated; // true if we stopped early at the result cap

  const GenerationResult({
    required this.schedules,
    this.conflicts = const [],
    this.emptyCourses = const [],
    this.alternatives = const [],
    this.truncated = false,
  });

  bool get hasSchedules => schedules.isNotEmpty;
}
