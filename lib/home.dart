/*
The one and only page of Jadwali. It is made of three steps, one under the other:
  1. Courses & sections: the student adds courses and their sections,
     or loads ready-made demo data from the AppBar
  2. Preferences: morning/evening, preferred doctors, max days, fewer gaps
  3. Schedules: after pressing "Generate schedules", the best schedules are
     shown in a weekly grid, or the clashing courses if nothing fits
All the data of the page lives in _HomeState and is changed inside setState.
 */

import 'package:flutter/material.dart';
import 'course.dart';
import 'scheduler.dart';
import 'demo_data.dart';
import 'course_form.dart';
import 'preferences.dart';
import 'results.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final Scheduler _scheduler = Scheduler();

  // inputs
  List<Course> _courses = [];
  Preferences _prefs = Preferences();
  int _colorIndex = 0; // next color to give to a new course

  // results
  bool _generated = false; // true after pressing "Generate schedules"
  String _message = ''; // error message, e.g. a course without sections
  List<Schedule> _schedules = [];
  List<Clash> _clashes = [];
  List<Alternative> _alternatives = [];
  Alternative? _alternative; // the alternative being shown, or null
  int _index = 0; // which schedule is shown, starting at 0

  // every doctor that teaches at least one section, sorted by name
  List<String> _doctors() {
    List<String> doctors = [];
    for (Course c in _courses) {
      for (Section s in c.sections) {
        if (!doctors.contains(s.doctor)) {
          doctors.add(s.doctor);
        }
      }
    }
    doctors.sort();
    return doctors;
  }

  // called whenever the courses change: the old results are no longer valid.
  // (always called from inside setState)
  void _clearResults() {
    _generated = false;
    _message = '';
    _schedules = [];
    _clashes = [];
    _alternatives = [];
    _alternative = null;
    _index = 0;
    // forget preferred doctors who no longer teach any section
    List<String> doctors = _doctors();
    _prefs.doctors.removeWhere((d) => !doctors.contains(d));
  }

  // ------------------------------------------------------------ demo data
  void _loadDemo() {
    setState(() {
      _courses = getDemoCourses();
      _colorIndex = _courses.length;
      _prefs = Preferences();
      _clearResults();
    });
  }

  void _loadConflictDemo() {
    setState(() {
      _courses = getConflictCourses();
      _colorIndex = _courses.length;
      _prefs = Preferences();
      _clearResults();
    });
  }

  void _resetAll() {
    setState(() {
      _courses = [];
      _colorIndex = 0;
      _prefs = Preferences();
      _clearResults();
    });
  }

  // -------------------------------------------------------------- courses
  void _addCourse(String code, String name) {
    setState(() {
      Color color = courseColors[_colorIndex % courseColors.length];
      _colorIndex++;
      _courses.add(Course(code, name, color));
      _clearResults();
    });
  }

  void _deleteCourse(Course course) {
    setState(() {
      _courses.remove(course);
      _clearResults();
    });
  }

  void _addSection(Course course, Section section) {
    setState(() {
      course.addSection(section);
      _clearResults();
    });
  }

  void _deleteSection(Course course, Section section) {
    setState(() {
      course.removeSection(section);
      _clearResults();
    });
  }

  // opens the dialog to add a course
  void _openCourseDialog() {
    showDialog(
      context: context,
      builder: (context) => CourseDialog(courses: _courses, addCourse: _addCourse),
    );
  }

  // opens the dialog to add a section to [course]
  void _openSectionDialog(Course course) {
    showDialog(
      context: context,
      builder: (context) => SectionDialog(course: course, addSection: _addSection),
    );
  }

  // ---------------------------------------------------------- preferences
  void _updatePreferences(Preferences prefs) {
    setState(() {
      _prefs = prefs;
    });
    // the scores depend on the preferences, so generate again if needed
    if (_generated) {
      _generate();
    }
  }

  // ------------------------------------------------------------- generate
  void _generate() {
    setState(() {
      _clearResults();
      _generated = true;

      if (_courses.isEmpty) {
        _message = 'Add at least one course first.';
        return;
      }
      for (Course c in _courses) {
        if (c.sections.isEmpty) {
          _message = '${c.code} has no sections. Add at least one section.';
          return;
        }
      }

      _schedules = _scheduler.generateSchedules(_courses, _prefs);
      if (_schedules.isEmpty) {
        _clashes = _scheduler.findClashes(_courses);
        _alternatives = _scheduler.findAlternatives(_courses, _prefs);
      }
    });
  }

  void _next() {
    setState(() {
      _index++;
    });
  }

  void _previous() {
    setState(() {
      _index--;
    });
  }

  void _showAlternative(Alternative alternative) {
    setState(() {
      _alternative = alternative;
      _index = 0;
    });
  }

  void _backToClashes() {
    setState(() {
      _alternative = null;
      _index = 0;
    });
  }

  // ---------------------------------------------------------------- build
  // numbered title of each step
  Widget _stepTitle(String number, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: yellow,
            child: Text(number,
                style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
                Text(subtitle, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // what step 3 shows, depending on the state
  Widget _results() {
    if (!_generated) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.calendar_view_week, size: 60, color: yellow),
              SizedBox(height: 8),
              Text('Your schedules will appear here',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('Add your courses, choose your preferences, then press '
                  '"Generate schedules".',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }
    if (_message.isNotEmpty) {
      return Card(
        color: Colors.red.shade50,
        child: ListTile(
          leading: Icon(Icons.error_outline, color: Colors.red.shade700),
          title: Text(_message),
        ),
      );
    }
    if (_alternative != null) {
      return ScheduleView(
        schedules: _alternative!.schedules,
        index: _index,
        previous: _previous,
        next: _next,
        alternative: _alternative,
        backToClashes: _backToClashes,
      );
    }
    if (_schedules.isNotEmpty) {
      return ScheduleView(
        schedules: _schedules,
        index: _index,
        previous: _previous,
        next: _next,
        alternative: null,
        backToClashes: _backToClashes,
      );
    }
    return ClashView(
      clashes: _clashes,
      alternatives: _alternatives,
      showAlternative: _showAlternative,
    );
  }

  @override
  Widget build(BuildContext context) {
    // on a wide screen (tablet, laptop) keep the page at most 700 pixels wide
    double screenWidth = MediaQuery.of(context).size.width;
    double pageWidth = screenWidth > 700 ? 700 : screenWidth;

    String coursesText = _courses.isEmpty
        ? 'Add the courses you want this semester'
        : '${_courses.length} courses';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwali',
            style: TextStyle(color: yellow, fontSize: 24, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: navy,
        foregroundColor: Colors.white, // color of the icons
        actions: [
          // displays the demo data icon in the AppBar
          Tooltip(
            message: 'Load demo data',
            child: IconButton(onPressed: _loadDemo, icon: const Icon(Icons.auto_awesome)),
          ),
          // displays the conflict demo icon in the AppBar
          Tooltip(
            message: 'Load conflict demo',
            child: IconButton(onPressed: _loadConflictDemo, icon: const Icon(Icons.flash_on)),
          ),
          // displays the reset icon in the AppBar
          Tooltip(
            message: 'Reset',
            child: IconButton(onPressed: _resetAll, icon: const Icon(Icons.restore)),
          ),
        ],
      ),
      body: Center(
        child: SizedBox(
          width: pageWidth,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              // ---------------- navy banner at the top of the page
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your semester, without clashes',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 6),
                          Text('Add your courses, choose what you prefer, and Jadwali '
                              'finds the best schedule for you.',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    SizedBox(width: 12),
                    Icon(Icons.calendar_month, color: yellow, size: 52),
                  ],
                ),
              ),

              // ---------------- step 1
              _stepTitle('1', 'Courses & sections', coursesText),
              if (_courses.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text('No courses yet',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Add a course, or try the app with ready-made data.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _loadDemo,
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('Load demo data'),
                        ),
                      ],
                    ),
                  ),
                ),
              for (Course course in _courses)
                CourseCard(
                  course: course,
                  addSection: _openSectionDialog,
                  deleteCourse: _deleteCourse,
                  deleteSection: _deleteSection,
                ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: _openCourseDialog,
                style: OutlinedButton.styleFrom(
                  foregroundColor: navy,
                  side: const BorderSide(color: navy, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add course', style: TextStyle(fontWeight: FontWeight.bold)),
              ),

              // ---------------- step 2
              _stepTitle('2', 'Preferences', 'They decide how the schedules are ranked'),
              PreferencesCard(
                prefs: _prefs,
                doctors: _doctors(),
                updatePreferences: _updatePreferences,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _generate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: yellow,
                  foregroundColor: navy,
                  elevation: 3,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate schedules'),
              ),

              // ---------------- step 3
              _stepTitle('3', 'Schedules', 'Every combination with no time conflict, best first'),
              _results(),
            ],
          ),
        ),
      ),
    );
  }
}
