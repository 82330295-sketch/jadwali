/*
Widgets used to enter the courses:
  - CourseCard: shows one course and its sections, with delete buttons
  - CourseDialog: AlertDialog to add a new course (code + name)
  - SectionDialog: AlertDialog to add a section (doctor, days, start and end time)
Each widget receives callback functions (like updateCar in the week 6 example),
so the data is changed in the home page, inside setState.
 */

import 'package:flutter/material.dart';
import 'course.dart';

// ---------------------------------------------------------------------------
// CourseCard: one course with its list of sections
// ---------------------------------------------------------------------------
class CourseCard extends StatelessWidget {
  const CourseCard({
    required this.course,
    required this.addSection,
    required this.deleteCourse,
    required this.deleteSection,
    super.key,
  });
  final Course course;
  final Function(Course) addSection;
  final Function(Course) deleteCourse;
  final Function(Course, Section) deleteSection;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias, // so the colored header follows the rounded corners
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header: course color, code and name, delete button
          Container(
            color: course.color.withAlpha(40),
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              children: [
                CircleAvatar(radius: 7, backgroundColor: course.color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    course.toString(),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Tooltip(
                  message: 'Delete course',
                  child: IconButton(
                    onPressed: () {
                      deleteCourse(course);
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              ],
            ),
          ),
          if (course.sections.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Text('No sections yet, add at least one.',
                  style: TextStyle(color: Colors.red)),
            ),
          // one row for every section
          for (Section section in course.sections)
            ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 15,
                backgroundColor: Colors.grey.shade200,
                child: Text(section.label,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              title: Text(section.doctor, style: const TextStyle(fontSize: 15)),
              subtitle: Text('${section.daysText()}  •  ${section.timeText()}'),
              trailing: IconButton(
                onPressed: () {
                  deleteSection(course, section);
                },
                icon: const Icon(Icons.close, size: 20),
              ),
            ),
          TextButton.icon(
            onPressed: () {
              addSection(course);
            },
            icon: const Icon(Icons.add),
            label: const Text('Add section'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CourseDialog: add a new course
// ---------------------------------------------------------------------------
class CourseDialog extends StatefulWidget {
  const CourseDialog({required this.courses, required this.addCourse, super.key});
  final List<Course> courses; // used to check that the code is not repeated
  final Function(String, String) addCourse; // code, name

  @override
  State<CourseDialog> createState() => _CourseDialogState();
}

class _CourseDialogState extends State<CourseDialog> {
  final TextEditingController _code = TextEditingController();
  final TextEditingController _name = TextEditingController();
  String _error = '';

  void _save() {
    String code = _code.text.trim().toUpperCase();
    String name = _name.text.trim();
    String error = '';
    if (code.isEmpty || name.isEmpty) {
      error = 'Please enter the course code and name';
    }
    for (Course c in widget.courses) {
      if (c.code == code) {
        error = '$code is already in your list';
      }
    }
    if (error.isNotEmpty) {
      setState(() {
        _error = error;
      });
      return;
    }
    widget.addCourse(code, name); // send the new course back to the home page
    Navigator.pop(context); // close the dialog
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add course'),
      content: Column(
        mainAxisSize: MainAxisSize.min, // the dialog takes only the space it needs
        children: [
          TextField(
            controller: _code,
            decoration: const InputDecoration(
                labelText: 'Course code', hintText: 'e.g. CSCI 410'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
                labelText: 'Course name', hintText: 'e.g. Mobile Application'),
          ),
          if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error, style: const TextStyle(color: Colors.red)),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Add')),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// SectionDialog: add a section to a course
// ---------------------------------------------------------------------------
class SectionDialog extends StatefulWidget {
  const SectionDialog({required this.course, required this.addSection, super.key});
  final Course course;
  final Function(Course, Section) addSection;

  @override
  State<SectionDialog> createState() => _SectionDialogState();
}

class _SectionDialogState extends State<SectionDialog> {
  final TextEditingController _doctor = TextEditingController();
  final List<int> _days = []; // selected day numbers
  int _start = 8 * 60; // 8:00 AM
  int _end = 9 * 60 + 15; // 9:15 AM
  String _error = '';

  // all the times shown in the dropdowns: from 7:00 AM to 9:00 PM, every 5 minutes
  List<int> _times() {
    List<int> times = [];
    for (int m = 7 * 60; m <= 21 * 60; m += 5) {
      times.add(m);
    }
    return times;
  }

  // checkbox for one day, used twice in two rows below
  Widget _dayCheckbox(int day) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          value: _days.contains(day),
          onChanged: (bool? value) {
            setState(() {
              if (value == true) {
                _days.add(day);
              } else {
                _days.remove(day);
              }
              _days.sort(); // keep the days in order: Mon, Tue, ...
            });
          },
        ),
        Text(dayNames[day]),
      ],
    );
  }

  // dropdown to choose a time; [update] saves the chosen value
  Widget _timeDropdown(String label, int value, Function(int) update) {
    return DropdownMenu<int>(
      width: 200,
      label: Text(label),
      initialSelection: value,
      menuHeight: 250,
      onSelected: (int? selected) {
        if (selected != null) {
          setState(() {
            update(selected);
          });
        }
      },
      dropdownMenuEntries: _times().map<DropdownMenuEntry<int>>((int m) {
        return DropdownMenuEntry(value: m, label: formatTime(m));
      }).toList(),
    );
  }

  void _save() {
    String doctor = _doctor.text.trim();
    String error = '';
    if (doctor.isEmpty) {
      error = 'Please enter the doctor name';
    } else if (_days.isEmpty) {
      error = 'Please choose at least one day';
    } else if (_end <= _start) {
      error = 'The class must end after it starts';
    }
    if (error.isNotEmpty) {
      setState(() {
        _error = error;
      });
      return;
    }
    Section section = Section(widget.course.nextLabel(), doctor, List.from(_days), _start, _end);
    widget.addSection(widget.course, section);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Section ${widget.course.nextLabel()} of ${widget.course.code}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _doctor,
              decoration: const InputDecoration(
                  labelText: 'Doctor', hintText: 'e.g. Dr. Mansour'),
            ),
            const SizedBox(height: 16),
            const Text('Days', style: TextStyle(fontWeight: FontWeight.bold)),
            Row(children: [_dayCheckbox(0), _dayCheckbox(1), _dayCheckbox(2)]),
            Row(children: [_dayCheckbox(3), _dayCheckbox(4), _dayCheckbox(5)]),
            const SizedBox(height: 12),
            _timeDropdown('Starts', _start, (int m) => _start = m),
            const SizedBox(height: 12),
            _timeDropdown('Ends', _end, (int m) => _end = m),
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Add section')),
      ],
    );
  }
}
