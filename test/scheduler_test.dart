// Unit tests for the logic in course.dart and scheduler.dart.
// Run them with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jadwali/course.dart';
import 'package:jadwali/demo_data.dart';
import 'package:jadwali/scheduler.dart';

void main() {
  Scheduler scheduler = Scheduler();

  test('sections at the same time on the same day conflict', () {
    Section a = Section('A', 'Dr. X', [mon], t(9), t(10));
    Section b = Section('B', 'Dr. Y', [mon], t(9, 30), t(10, 30));
    expect(a.conflictsWith(b), true);
  });

  test('same time on different days does not conflict', () {
    Section a = Section('A', 'Dr. X', [mon], t(9), t(10));
    Section b = Section('B', 'Dr. Y', [tue], t(9), t(10));
    expect(a.conflictsWith(b), false);
  });

  test('back-to-back classes do not conflict', () {
    Section a = Section('A', 'Dr. X', [mon], t(9), t(10));
    Section b = Section('B', 'Dr. Y', [mon], t(10), t(11));
    expect(a.conflictsWith(b), false);
  });

  test('formatTime writes 12-hour times', () {
    expect(formatTime(t(8, 30)), '8:30 AM');
    expect(formatTime(t(12)), '12:00 PM');
    expect(formatTime(t(15, 5)), '3:05 PM');
  });

  test('only conflict-free combinations are generated', () {
    Course a = Course('A', 'Course A', Colors.red);
    a.addSection(Section('1', 'Dr. X', [mon], t(9), t(10)));
    a.addSection(Section('2', 'Dr. X', [mon], t(11), t(12)));
    Course b = Course('B', 'Course B', Colors.blue);
    b.addSection(Section('1', 'Dr. Y', [mon], t(9), t(10))); // clashes with A1

    List<Schedule> schedules = scheduler.generateSchedules([a, b], Preferences());
    expect(schedules.length, 1);
    expect(schedules[0].choices[0].section.label, '2');
  });

  test('demo schedules are sorted best first and have no conflict', () {
    Preferences prefs = Preferences();
    prefs.timeOfDay = 'morning';
    List<Schedule> schedules = scheduler.generateSchedules(getDemoCourses(), prefs);
    expect(schedules.isNotEmpty, true);
    for (int i = 1; i < schedules.length; i++) {
      expect(schedules[i - 1].score >= schedules[i].score, true);
    }
    for (Schedule s in schedules) {
      for (int i = 0; i < s.choices.length; i++) {
        for (int j = i + 1; j < s.choices.length; j++) {
          expect(s.choices[i].section.conflictsWith(s.choices[j].section), false);
        }
      }
    }
  });

  test('conflict demo finds the clashing pair and the alternatives', () {
    List<Course> courses = getConflictCourses();
    expect(scheduler.generateSchedules(courses, Preferences()).isEmpty, true);

    List<Clash> clashes = scheduler.findClashes(courses);
    expect(clashes.length, 1);
    expect(clashes[0].first.code, 'CSCI 250');
    expect(clashes[0].second.code, 'PHYS 220');

    List<String> dropped = [];
    for (Alternative a in scheduler.findAlternatives(courses, Preferences())) {
      dropped.add(a.dropped.code);
    }
    expect(dropped.contains('CSCI 250'), true);
    expect(dropped.contains('PHYS 220'), true);
  });

  test('morning preference: an evening class halves the score', () {
    Course m = Course('M', 'Morning', Colors.red);
    m.addSection(Section('1', 'Dr. X', [mon], t(8), t(9)));
    Course e = Course('E', 'Evening', Colors.blue);
    e.addSection(Section('1', 'Dr. Y', [tue], t(16), t(17)));
    Preferences prefs = Preferences();
    prefs.timeOfDay = 'morning';

    Schedule s = Schedule([Choice(m, m.sections[0]), Choice(e, e.sections[0])]);
    scheduler.scoreSchedule(s, prefs);
    expect(s.score, 50);
  });

  test('preferred doctor gives 100, the other doctor gives 0', () {
    Course c = Course('C', 'Course', Colors.red);
    c.addSection(Section('1', 'Dr. Good', [mon], t(9), t(10)));
    c.addSection(Section('2', 'Dr. Other', [mon], t(11), t(12)));
    Preferences prefs = Preferences();
    prefs.doctors.add('Dr. Good');

    Schedule good = Schedule([Choice(c, c.sections[0])]);
    Schedule other = Schedule([Choice(c, c.sections[1])]);
    scheduler.scoreSchedule(good, prefs);
    scheduler.scoreSchedule(other, prefs);
    expect(good.score, 100);
    expect(other.score, 0);
  });

  test('gaps are counted for every day', () {
    Course a = Course('A', 'A', Colors.red);
    a.addSection(Section('1', 'Dr. X', [mon, wed], t(8), t(9)));
    Course b = Course('B', 'B', Colors.blue);
    b.addSection(Section('1', 'Dr. Y', [mon, wed], t(11), t(12)));
    Schedule s = Schedule([Choice(a, a.sections[0]), Choice(b, b.sections[0])]);
    expect(s.gapMinutes(), 240); // 2 hours on Monday + 2 hours on Wednesday
    expect(s.dayCount(), 2);
  });
}
