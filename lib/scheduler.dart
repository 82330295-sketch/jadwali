/*
The logic of Jadwali. This file has no widgets, only calculations:
  1. generateSchedules: builds every combination of sections (one section per
     course) where no two sections conflict. It uses backtracking.
  2. scoreSchedule: gives each schedule a score from 0 to 100 using the
     student's preferences, then the schedules are sorted best first.
  3. findClashes: when no schedule exists, finds the pairs of courses that
     clash in every one of their sections.
  4. findAlternatives: tries again without one course at a time, to suggest
     what the student can do instead.
 */

import 'course.dart';

// a course together with the section chosen for it in a schedule
class Choice {
  final Course _course;
  final Section _section;

  Choice(this._course, this._section);

  Course get course => _course;
  Section get section => _section;
}

// a complete schedule: one chosen section for every course, with no conflict
class Schedule {
  final List<Choice> _choices;
  // score and details are public fields: Dart creates their getter and setter
  int score = 100;
  List<String> details = []; // how the score was calculated, e.g. 'Morning: 90%'

  Schedule(this._choices);

  List<Choice> get choices => _choices;

  // number of days on which the student has at least one class
  int dayCount() {
    List<int> days = [];
    for (Choice c in _choices) {
      for (int day in c.section.days) {
        if (!days.contains(day)) {
          days.add(day);
        }
      }
    }
    return days.length;
  }

  // total waiting time between classes during the week, in minutes
  int gapMinutes() {
    int total = 0;
    for (int day = 0; day < dayNames.length; day++) {
      // collect the sections of this day
      List<Section> today = [];
      for (Choice c in _choices) {
        if (c.section.days.contains(day)) {
          today.add(c.section);
        }
      }
      // sort them by start time, then add the gap between each two classes
      today.sort((a, b) => a.start - b.start);
      for (int i = 1; i < today.length; i++) {
        int gap = today[i].start - today[i - 1].end;
        if (gap > 0) {
          total += gap;
        }
      }
    }
    return total;
  }
}

// two courses that can never be taken together
class Clash {
  final Course _first;
  final Course _second;

  Clash(this._first, this._second);

  Course get first => _first;
  Course get second => _second;
}

// the schedules the student gets after dropping one course
class Alternative {
  final Course _dropped;
  final List<Schedule> _schedules;

  Alternative(this._dropped, this._schedules);

  Course get dropped => _dropped;
  List<Schedule> get schedules => _schedules;
}

class Scheduler {
  // stop after this many schedules so the app stays fast
  static const int maxSchedules = 1000;

  // weight of each preference in the score (they add up to 100)
  static const double timeWeight = 30;
  static const double doctorWeight = 30;
  static const double daysWeight = 20;
  static const double gapsWeight = 20;

  // returns all conflict-free schedules, best score first
  List<Schedule> generateSchedules(List<Course> courses, Preferences prefs) {
    List<Schedule> result = [];
    List<Choice> current = [];
    _search(courses, 0, current, result);

    for (Schedule s in result) {
      scoreSchedule(s, prefs);
    }
    // best score first; if two scores are equal, fewer days first,
    // and if the days are equal too, fewer gaps first
    result.sort((a, b) {
      if (a.score != b.score) return b.score - a.score;
      if (a.dayCount() != b.dayCount()) return a.dayCount() - b.dayCount();
      return a.gapMinutes() - b.gapMinutes();
    });
    return result;
  }

  /*
  Backtracking: choose a section for course number [index], then call the same
  function for the next course. A section is only chosen if it does not
  conflict with the sections chosen before it, so a wrong path stops early.
  When every course has a section, the combination is a complete schedule.
   */
  void _search(List<Course> courses, int index, List<Choice> current,
      List<Schedule> result) {
    if (result.length >= maxSchedules) return;

    if (index == courses.length) {
      // every course has a section: save a copy of the current choices
      result.add(Schedule(List.from(current)));
      return;
    }

    Course course = courses[index];
    for (Section section in course.sections) {
      bool fits = true;
      for (Choice c in current) {
        if (c.section.conflictsWith(section)) {
          fits = false;
          break;
        }
      }
      if (fits) {
        current.add(Choice(course, section)); // choose this section
        _search(courses, index + 1, current, result); // go to the next course
        current.removeLast(); // undo the choice and try the next section
      }
    }
  }

  /*
  Each active preference gives a value between 0 and 1. The score is the
  weighted average of the active preferences only, so if the student only
  cares about mornings, the morning preference counts for the full 100.
  With no preferences at all, every schedule scores 100.
   */
  void scoreSchedule(Schedule schedule, Preferences prefs) {
    double total = 0;
    double weights = 0;
    List<String> details = [];

    // 1. morning or evening classes
    if (prefs.timeOfDay != 'any') {
      double sum = 0;
      for (Choice c in schedule.choices) {
        sum += _timeFit(c.section, prefs.timeOfDay);
      }
      double part = sum / schedule.choices.length;
      total += part * timeWeight;
      weights += timeWeight;
      String name = prefs.timeOfDay == 'morning' ? 'Morning' : 'Evening';
      details.add('$name: ${(part * 100).round()}%');
    }

    // 2. preferred doctors: only count the courses where a preferred
    // doctor teaches at least one section
    if (prefs.doctors.isNotEmpty) {
      int possible = 0;
      int matched = 0;
      for (Choice c in schedule.choices) {
        bool available = false;
        for (Section s in c.course.sections) {
          if (prefs.doctors.contains(s.doctor)) {
            available = true;
          }
        }
        if (available) {
          possible++;
          if (prefs.doctors.contains(c.section.doctor)) {
            matched++;
          }
        }
      }
      if (possible > 0) {
        double part = matched / possible;
        total += part * doctorWeight;
        weights += doctorWeight;
        details.add('Doctors: ${(part * 100).round()}%');
      }
    }

    // 3. maximum days on campus: each extra day costs half of the points
    if (prefs.maxDays > 0) {
      int extra = schedule.dayCount() - prefs.maxDays;
      double part = 1;
      if (extra > 0) {
        part = 1 - 0.5 * extra;
      }
      if (part < 0) {
        part = 0;
      }
      total += part * daysWeight;
      weights += daysWeight;
      details.add('Max ${prefs.maxDays} days: ${(part * 100).round()}%');
    }

    // 4. fewer gaps: 0 hours of waiting = 100%, 10 hours or more = 0%
    if (prefs.fewerGaps) {
      int gaps = schedule.gapMinutes();
      if (gaps > 600) {
        gaps = 600;
      }
      double part = 1 - gaps / 600;
      total += part * gapsWeight;
      weights += gapsWeight;
      details.add('Few gaps: ${(part * 100).round()}%');
    }

    if (weights == 0) {
      schedule.score = 100;
    } else {
      schedule.score = (total / weights * 100).round();
    }
    schedule.details = details;
  }

  // 1 if the class is in the preferred part of the day,
  // 0.5 around midday (12 PM to 2 PM), 0 in the opposite part
  double _timeFit(Section section, String timeOfDay) {
    int noon = 12 * 60;
    int twoPm = 14 * 60;
    if (timeOfDay == 'morning') {
      if (section.start < noon) return 1;
      if (section.start < twoPm) return 0.5;
      return 0;
    } else {
      if (section.start >= twoPm) return 1;
      if (section.start >= noon) return 0.5;
      return 0;
    }
  }

  // pairs of courses where every section of the first overlaps
  // every section of the second
  List<Clash> findClashes(List<Course> courses) {
    List<Clash> clashes = [];
    for (int i = 0; i < courses.length; i++) {
      for (int j = i + 1; j < courses.length; j++) {
        bool alwaysClash = true;
        for (Section a in courses[i].sections) {
          for (Section b in courses[j].sections) {
            if (!a.conflictsWith(b)) {
              alwaysClash = false;
            }
          }
        }
        if (alwaysClash) {
          clashes.add(Clash(courses[i], courses[j]));
        }
      }
    }
    return clashes;
  }

  // for every course, generate again without it and keep the options that work
  List<Alternative> findAlternatives(List<Course> courses, Preferences prefs) {
    List<Alternative> alternatives = [];
    if (courses.length < 2) return alternatives;

    for (Course dropped in courses) {
      List<Course> rest = [];
      for (Course c in courses) {
        if (c != dropped) {
          rest.add(c);
        }
      }
      List<Schedule> schedules = generateSchedules(rest, prefs);
      if (schedules.isNotEmpty) {
        alternatives.add(Alternative(dropped, schedules));
      }
    }
    // the alternative with the best schedule first
    alternatives.sort((a, b) => b.schedules[0].score - a.schedules[0].score);
    return alternatives;
  }
}
