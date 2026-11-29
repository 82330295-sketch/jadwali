/*
Data classes used by the Jadwali application:
  - Section: one offering of a course (doctor, days and time)
  - Course: a course code, its name, its color and its list of sections
  - Preferences: what the student prefers (morning/evening, doctors, ...)
Times are stored as "minutes since midnight", for example 8:30 AM = 8 * 60 + 30 = 510.
This makes comparing two times a simple comparison of two numbers.
Days are stored as numbers: 0 = Monday, 1 = Tuesday, ... 5 = Saturday.
 */

import 'package:flutter/material.dart';

// names of the days, the index of each name is the day number
List<String> dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

// main colors of the app: navy, yellow and white
const Color navy = Color(0xFF14213D);
const Color yellow = Color(0xFFFFC300);
const Color lightBackground = Color(0xFFF4F6FB); // almost white, so the white cards stand out

// colors given to the courses, one color for each course
List<Color> courseColors = [
  const Color(0xFF2B59C3), // blue
  const Color(0xFFE4572E), // coral
  const Color(0xFF3FA66B), // green
  const Color(0xFFF2B705), // yellow
  const Color(0xFF7B5EA7), // purple
  const Color(0xFF2B6CB0), // blue
  const Color(0xFFD14D8B), // pink
  const Color(0xFF8C6D46), // brown
];

// converts minutes since midnight to text, for example 510 becomes '8:30 AM'
String formatTime(int minutes) {
  int hour = minutes ~/ 60; // ~/ is integer division
  int minute = minutes % 60;
  String suffix = hour < 12 ? 'AM' : 'PM';
  if (hour > 12) {
    hour = hour - 12;
  }
  if (hour == 0) {
    hour = 12;
  }
  String minuteText = minute < 10 ? '0$minute' : '$minute';
  return '$hour:$minuteText $suffix';
}

// class to represent one section of a course
class Section {
  final String _label; // section name, for example 'A'
  final String _doctor;
  final List<int> _days; // day numbers, for example [0, 2] = Monday and Wednesday
  final int _start; // start time in minutes since midnight
  final int _end; // end time in minutes since midnight

  Section(this._label, this._doctor, this._days, this._start, this._end);

  // getters
  String get label => _label;
  String get doctor => _doctor;
  List<int> get days => _days;
  int get start => _start;
  int get end => _end;

  // two sections conflict if they meet on the same day and their times overlap.
  // a class that ends at 9:15 and another that starts at 9:15 do NOT conflict.
  bool conflictsWith(Section other) {
    for (int day in _days) {
      if (other.days.contains(day)) {
        if (_start < other.end && other.start < _end) {
          return true;
        }
      }
    }
    return false;
  }

  // returns the days as text, for example 'Mon Wed'
  String daysText() {
    String text = '';
    for (int day in _days) {
      text += '${dayNames[day]} ';
    }
    return text.trim();
  }

  // returns the time as text, for example '8:00 AM - 9:15 AM'
  String timeText() {
    return '${formatTime(_start)} - ${formatTime(_end)}';
  }

  // section description displayed in the course card
  @override
  String toString() {
    return 'Section $_label: $_doctor';
  }
}

// class to represent a course and its sections
class Course {
  final String _code; // for example 'CSCI 410'
  final String _name; // for example 'Mobile Application'
  final Color _color;
  final List<Section> _sections = [];

  Course(this._code, this._name, this._color);

  // getters
  String get code => _code;
  String get name => _name;
  Color get color => _color;
  List<Section> get sections => _sections;

  void addSection(Section section) {
    _sections.add(section);
  }

  void removeSection(Section section) {
    _sections.remove(section);
  }

  // returns the next free section letter: A, then B, then C ...
  String nextLabel() {
    String letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (int i = 0; i < letters.length; i++) {
      bool used = false;
      for (Section s in _sections) {
        if (s.label == letters[i]) {
          used = true;
        }
      }
      if (!used) {
        return letters[i];
      }
    }
    return '${_sections.length + 1}';
  }

  @override
  String toString() {
    return '$_code - $_name';
  }
}

// the student's preferences. The fields are public, so Dart creates
// a getter and a setter for each one automatically.
class Preferences {
  String timeOfDay = 'any'; // 'any', 'morning' or 'evening'
  List<String> doctors = []; // preferred doctors
  int maxDays = 0; // maximum days on campus, 0 means no limit
  bool fewerGaps = false; // true if the student wants less waiting time
}
