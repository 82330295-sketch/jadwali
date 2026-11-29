/*
Ready-made courses, so the app can be shown without typing everything.
  - getDemoCourses: a normal semester with many possible schedules
  - getConflictCourses: a semester where CSCI 250 and PHYS 220 clash in
    every section, to show the conflict message and the alternatives
The lists are created inside functions, so every time the user presses
"Load demo data" they get a fresh copy (the user may have changed the old one).
 */

import 'course.dart';

// converts an hour and minutes to minutes since midnight, e.g. t(8, 30) = 510
int t(int hour, [int minute = 0]) {
  return hour * 60 + minute;
}

// day numbers used below
const int mon = 0, tue = 1, wed = 2, thu = 3, fri = 4;

List<Course> getDemoCourses() {
  Course csci250 = Course('CSCI 250', 'Data Structures', courseColors[0]);
  csci250.addSection(Section('A', 'Dr. Haddad', [mon, wed, fri], t(8), t(8, 50)));
  csci250.addSection(Section('B', 'Dr. Khalil', [mon, wed, fri], t(10), t(10, 50)));
  csci250.addSection(Section('C', 'Dr. Haddad', [tue, thu], t(14), t(15, 15)));

  Course math270 = Course('MATH 270', 'Linear Algebra', courseColors[1]);
  math270.addSection(Section('A', 'Dr. Saad', [tue, thu], t(8), t(9, 15)));
  math270.addSection(Section('B', 'Dr. Nasser', [mon, wed], t(11), t(12, 15)));

  Course phys220 = Course('PHYS 220', 'Physics II', courseColors[2]);
  phys220.addSection(Section('A', 'Dr. Fares', [mon, wed, fri], t(9), t(9, 50)));
  phys220.addSection(Section('B', 'Dr. Fares', [tue, thu], t(11), t(12, 15)));
  phys220.addSection(Section('C', 'Dr. Rizk', [mon, wed], t(15, 30), t(16, 45)));

  Course csci410 = Course('CSCI 410', 'Mobile Application', courseColors[3]);
  csci410.addSection(Section('A', 'Dr. Mansour', [tue, thu], t(9, 30), t(10, 45)));
  csci410.addSection(Section('B', 'Dr. Mansour', [mon, wed], t(13), t(14, 15)));

  Course engl202 = Course('ENGL 202', 'Technical Writing', courseColors[4]);
  engl202.addSection(Section('A', 'Dr. Ayoub', [fri], t(11), t(13, 30)));
  engl202.addSection(Section('B', 'Dr. Ayoub', [tue, thu], t(12, 30), t(13, 45)));

  return [csci250, math270, phys220, csci410, engl202];
}

List<Course> getConflictCourses() {
  // every section of CSCI 250 overlaps every section of PHYS 220 on Mon/Wed
  Course csci250 = Course('CSCI 250', 'Data Structures', courseColors[0]);
  csci250.addSection(Section('A', 'Dr. Haddad', [mon, wed], t(9), t(10, 15)));
  csci250.addSection(Section('B', 'Dr. Khalil', [mon, wed], t(10), t(11, 15)));

  Course phys220 = Course('PHYS 220', 'Physics II', courseColors[2]);
  phys220.addSection(Section('A', 'Dr. Fares', [mon, wed], t(9, 30), t(10, 45)));
  phys220.addSection(Section('B', 'Dr. Rizk', [mon, wed, fri], t(10), t(10, 50)));

  Course math270 = Course('MATH 270', 'Linear Algebra', courseColors[1]);
  math270.addSection(Section('A', 'Dr. Saad', [tue, thu], t(8), t(9, 15)));
  math270.addSection(Section('B', 'Dr. Nasser', [mon, wed], t(12, 30), t(13, 45)));

  Course csci410 = Course('CSCI 410', 'Mobile Application', courseColors[3]);
  csci410.addSection(Section('A', 'Dr. Mansour', [tue, thu], t(9, 30), t(10, 45)));
  csci410.addSection(Section('B', 'Dr. Mansour', [mon, wed], t(14), t(15, 15)));

  return [csci250, phys220, math270, csci410];
}
