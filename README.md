# Jadwali — University Schedule Generator

Jadwali (جدولي, "my schedule") is a one-page Flutter app that builds the best
conflict-free class schedule for a semester. It uses no database: everything
stays in memory while the app is open.

1. **Enter courses and sections** (doctor, days, start and end time), or press
   the ✨ icon in the AppBar to **load demo data**.
2. **Set preferences**: morning or evening classes, preferred doctors,
   maximum days on campus, and fewer gaps between classes.
3. **Generate**: Jadwali finds *every* combination with no time conflict,
   scores each one out of 100, and ranks them best first.
4. **Browse** the schedules in a colored weekly grid with the ‹ › arrows.
5. **If nothing fits** (⚡ icon loads a conflict demo), Jadwali names the courses
   that clash in every section and suggests alternatives: the schedules you get
   by dropping one course.

## Run it

```bash
flutter pub get
flutter run
```

Run it on an Android emulator or phone from Android Studio. Run the tests with `flutter test`.

## Project structure

```
lib/
├── main.dart            MyApp and MaterialApp
├── home.dart            The one page: state, setState methods, AppBar, layout
├── course.dart          Section, Course and Preferences classes
├── scheduler.dart       ★ Logic: generation, scoring, clashes, alternatives
├── demo_data.dart       Demo semester and conflict demo
├── course_form.dart     Course card, add-course and add-section dialogs
├── preferences.dart     Radio buttons, checkboxes and dropdown for preferences
├── schedule_grid.dart   The colored weekly grid
└── results.dart         Score, arrows, clash view and alternatives
test/
├── scheduler_test.dart  Unit tests for the logic
└── widget_test.dart     Tests that tap through the app
```

## How the logic works (`lib/scheduler.dart`)

**Conflict check** (`Section.conflictsWith` in `course.dart`). Two sections
conflict if they share a day and their times overlap:
`start < other.end && other.start < end`. Back-to-back classes are allowed.

**Generation (backtracking).** Pick a section for course 1, then a section for
course 2 that doesn't clash with it, and so on. If a section clashes, it is
skipped immediately, so that whole path is never explored. A safety limit of
1000 schedules keeps the app fast.

**Score (0–100).** Each active preference gives a value from 0 to 1:

| Preference | Weight | How it is measured |
|---|---|---|
| Morning / Evening | 30 | Per class: 1 if in the preferred part of the day, 0.5 between 12 and 2 PM, 0 otherwise. Average over the classes. |
| Preferred doctors | 30 | Share of courses taught by a preferred doctor (only courses where one is available). |
| Max days | 20 | 1 if within the limit, minus 0.5 for each extra day. |
| Fewer gaps | 20 | 1 − (weekly waiting time ÷ 10 hours). |

The score is the **weighted average of the active preferences only**. Ties are
broken by fewer days on campus, then fewer gaps.

**When nothing fits.** For every pair of courses, check whether *every* section
of one overlaps *every* section of the other; those pairs are shown as the cause.
Then the generator runs again once per course, without that course, and the
options that work are listed as alternatives.

## Team

Mariam Ali Bazzal & Mohammad Shouman. See [TEAM.md](TEAM.md) for who owns
which files, the GitHub workflow and the presentation split.
