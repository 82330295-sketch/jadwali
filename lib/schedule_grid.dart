/*
Draws one schedule as a weekly calendar:
  - the days are the columns (Monday to Friday, and Saturday if needed)
  - every row is half an hour, from the first class of the week to the last one
  - a cell is filled with the course color when the course has a class then
The grid is built only with Column, Row, Expanded and Container widgets.
 */

import 'package:flutter/material.dart';
import 'course.dart';
import 'scheduler.dart';

class ScheduleGrid extends StatelessWidget {
  const ScheduleGrid({required this.schedule, super.key});
  final Schedule schedule;

  static const double rowHeight = 22; // height of one half hour
  static const double timeColumnWidth = 38; // width of the hours on the left

  // returns the course that has a class on [day] during the half hour that
  // starts at [minute], or null if the student is free at that time
  Choice? _choiceAt(int day, int minute) {
    for (Choice c in schedule.choices) {
      Section s = c.section;
      if (s.days.contains(day) && s.start < minute + 30 && minute < s.end) {
        return c;
      }
    }
    return null;
  }

  // one cell of the grid
  Widget _cell(int day, int minute) {
    Choice? choice = _choiceAt(day, minute);

    // empty cell: only thin grey lines
    if (choice == null) {
      return Container(
        height: rowHeight,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
                color: minute % 60 == 0 ? Colors.grey.shade300 : Colors.grey.shade100),
            left: BorderSide(color: Colors.grey.shade200),
          ),
        ),
      );
    }

    Section s = choice.section;
    bool isFirst = s.start >= minute; // first half hour of this class
    bool isSecond = s.start >= minute - 30 && !isFirst; // second half hour
    bool isLast = s.end <= minute + 30; // last half hour of this class

    String text = '';
    if (isFirst) {
      text = choice.course.code;
    } else if (isSecond) {
      // section and start time without AM/PM, e.g. 'A 9:00'
      String start = formatTime(s.start).replaceAll(' AM', '').replaceAll(' PM', '');
      text = '${s.label} $start';
    }

    return Container(
      height: rowHeight,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: choice.course.color.withAlpha(isFirst ? 120 : 75),
        // round only the top of the first cell and the bottom of the last one
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(isFirst ? 6 : 0),
          bottom: Radius.circular(isLast ? 6 : 0),
        ),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis, // '...' if the text is too long
        style: TextStyle(
          fontSize: isFirst ? 10 : 9,
          fontWeight: isFirst ? FontWeight.bold : FontWeight.normal,
          color: Colors.black87,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // days to show: Monday to Friday, plus Saturday if a class meets on it
    List<int> days = [0, 1, 2, 3, 4];
    for (Choice c in schedule.choices) {
      if (c.section.days.contains(5) && !days.contains(5)) {
        days.add(5);
      }
    }

    // hours to show: at least 8 AM to 5 PM, more if a class is outside that
    int firstHour = 8;
    int lastHour = 17;
    for (Choice c in schedule.choices) {
      if (c.section.start ~/ 60 < firstHour) {
        firstHour = c.section.start ~/ 60;
      }
      int endHour = (c.section.end + 59) ~/ 60; // round up to the next hour
      if (endHour > lastHour) {
        lastHour = endHour;
      }
    }

    // the start of every half hour, e.g. 480 (8:00), 510 (8:30), ...
    List<int> rows = [];
    for (int m = firstHour * 60; m < lastHour * 60; m += 30) {
      rows.add(m);
    }

    return Column(
      children: [
        // first row: the day names
        Row(
          children: [
            const SizedBox(width: timeColumnWidth),
            for (int day in days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(dayNames[day],
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
        // one row for every half hour
        for (int minute in rows)
          Row(
            children: [
              SizedBox(
                width: timeColumnWidth,
                height: rowHeight,
                // write the hour only at the start of each hour, e.g. '9 AM'
                child: Text(
                  minute % 60 == 0 ? formatTime(minute).replaceAll(':00', '') : '',
                  style: const TextStyle(fontSize: 9, color: Colors.grey),
                ),
              ),
              for (int day in days) Expanded(child: _cell(day, minute)),
            ],
          ),
      ],
    );
  }
}
