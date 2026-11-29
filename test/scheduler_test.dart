import 'package:flutter_test/flutter_test.dart';
import 'package:jadwali/data/demo_data.dart';
import 'package:jadwali/logic/scheduler.dart';
import 'package:jadwali/models/models.dart';

int t(int h, [int m = 0]) => h * 60 + m;

Section sec(String label, Set<Day> days, int start, int end, {String dr = 'Dr. X'}) =>
    Section(label: label, instructor: dr, days: days, start: start, end: end);

void main() {
  final scheduler = Scheduler();

  group('Section.conflictsWith', () {
    test('overlapping times on the same day conflict', () {
      final a = sec('A', {Day.mon}, t(9), t(10));
      final b = sec('B', {Day.mon}, t(9, 30), t(10, 30));
      expect(a.conflictsWith(b), isTrue);
    });

    test('same time on different days does not conflict', () {
      final a = sec('A', {Day.mon}, t(9), t(10));
      final b = sec('B', {Day.tue}, t(9), t(10));
      expect(a.conflictsWith(b), isFalse);
    });

    test('back-to-back classes do not conflict', () {
      final a = sec('A', {Day.mon}, t(9), t(10));
      final b = sec('B', {Day.mon}, t(10), t(11));
      expect(a.conflictsWith(b), isFalse);
    });
  });

  group('generate', () {
    test('finds only conflict-free combinations', () {
      final courses = [
        Course(code: 'A', name: 'A', sections: [
          sec('1', {Day.mon}, t(9), t(10)),
          sec('2', {Day.mon}, t(11), t(12)),
        ]),
        Course(code: 'B', name: 'B', sections: [
          sec('1', {Day.mon}, t(9), t(10)), // clashes with A1
        ]),
      ];
      final result = scheduler.generate(courses, const Preferences());
      expect(result.schedules.length, 1);
      expect(result.schedules.first.picks.first.section.label, '2');
    });

    test('demo data gives schedules sorted best first', () {
      final result = scheduler.generate(
          demoCourses(), const Preferences(time: TimePreference.morning));
      expect(result.hasSchedules, isTrue);
      final scores = result.schedules.map((s) => s.score).toList();
      for (var i = 1; i < scores.length; i++) {
        expect(scores[i - 1] >= scores[i], isTrue);
      }
      for (final s in result.schedules) {
        for (var i = 0; i < s.picks.length; i++) {
          for (var j = i + 1; j < s.picks.length; j++) {
            expect(s.picks[i].section.conflictsWith(s.picks[j].section), isFalse);
          }
        }
      }
    });

    test('reports courses without sections', () {
      final result = scheduler.generate(
          [Course(code: 'EMPTY', name: 'Empty')], const Preferences());
      expect(result.emptyCourses.single.code, 'EMPTY');
    });
  });

  group('conflicts and alternatives', () {
    test('conflict demo names the clashing pair and offers alternatives', () {
      final result = scheduler.generate(conflictDemoCourses(), const Preferences());
      expect(result.hasSchedules, isFalse);
      expect(result.conflicts.length, 1);
      final pair = {result.conflicts.first.a.code, result.conflicts.first.b.code};
      expect(pair, {'CSCI 250', 'PHYS 220'});
      final dropped = result.alternatives.map((a) => a.dropped.code).toSet();
      expect(dropped, containsAll(['CSCI 250', 'PHYS 220']));
    });
  });

  group('score', () {
    final morning = Course(code: 'M', name: 'M', sections: [sec('1', {Day.mon}, t(8), t(9))]);
    final evening = Course(code: 'E', name: 'E', sections: [sec('1', {Day.tue}, t(16), t(17))]);

    test('morning preference: all-morning schedule scores 100', () {
      final s = scheduler.score(
          [Pick(morning, morning.sections.first)], const Preferences(time: TimePreference.morning));
      expect(s.score, 100);
    });

    test('morning preference: evening class lowers the score', () {
      final s = scheduler.score([
        Pick(morning, morning.sections.first),
        Pick(evening, evening.sections.first),
      ], const Preferences(time: TimePreference.morning));
      expect(s.score, 50);
    });

    test('preferred instructor raises the score', () {
      final c = Course(code: 'C', name: 'C', sections: [
        sec('1', {Day.mon}, t(9), t(10), dr: 'Dr. Good'),
        sec('2', {Day.mon}, t(11), t(12), dr: 'Dr. Other'),
      ]);
      const prefs = Preferences(preferredInstructors: {'Dr. Good'});
      expect(scheduler.score([Pick(c, c.sections[0])], prefs).score, 100);
      expect(scheduler.score([Pick(c, c.sections[1])], prefs).score, 0);
    });

    test('going over max days is penalised', () {
      const prefs = Preferences(maxDays: 1);
      final s = scheduler.score([
        Pick(morning, morning.sections.first),
        Pick(evening, evening.sections.first),
      ], prefs);
      expect(s.dayCount, 2);
      expect(s.score, 50);
    });

    test('gap minutes are counted per day', () {
      final a = Course(code: 'A', name: 'A', sections: [sec('1', {Day.mon, Day.wed}, t(8), t(9))]);
      final b = Course(code: 'B', name: 'B', sections: [sec('1', {Day.mon, Day.wed}, t(11), t(12))]);
      final picks = [Pick(a, a.sections.first), Pick(b, b.sections.first)];
      expect(Scheduler.gapMinutes(picks), 240); // 2 h on Mon + 2 h on Wed
    });
  });
}
