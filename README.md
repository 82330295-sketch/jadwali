# Jadwali — University Schedule Generator

Jadwali (جدولي, "my schedule") is a Flutter app that builds the best
conflict-free class schedule for a semester.

1. **Enter courses and sections** (instructor, days, time) — or press **Load demo data**.
2. **Set preferences**: morning or evening classes, preferred instructors,
   maximum days on campus, and fewer gaps between classes.
3. **Generate**: Jadwali finds *every* combination with no time conflict,
   scores each one out of 100, and ranks them best first.
4. **Browse** the schedules in a colored weekly grid with the ← → arrows
   (keyboard arrows work too).
5. **If nothing fits**, Jadwali names the courses that clash in every section
   and suggests alternatives (the best schedules you get by dropping one course).

## Run it

```bash
flutter pub get
flutter run
```

Works on Android, Windows and Web. Run the tests with `flutter test`.

## Project structure

```
lib/
├── main.dart                 App entry, Material 3 theme (light + dark)
├── models/models.dart        Course, Section, Preferences, Schedule, ...
├── logic/scheduler.dart      ★ Core logic: generation, scoring, conflicts
├── data/demo_data.dart       Demo semester + a conflict demo
├── state/app_state.dart      App state (ChangeNotifier)
└── ui/
    ├── home_page.dart        Responsive single screen (side-by-side / tabs)
    ├── courses_panel.dart    Step 1 – courses & sections list
    ├── dialogs.dart          Add / edit course and section dialogs
    ├── preferences_panel.dart Step 2 – preferences + Generate button
    ├── results_panel.dart    Step 3 – score, navigation, conflicts view
    ├── week_grid.dart        The weekly calendar drawing
    └── palette.dart          Course colors
test/
├── scheduler_test.dart       Unit tests for the logic
└── widget_test.dart          End-to-end UI tests
```

## How the logic works (`lib/logic/scheduler.dart`)

**Conflict check.** Two sections conflict if they share a day and their
times overlap: `start < other.end && other.start < end`. Back-to-back classes
are allowed.

**Generation (backtracking).** Pick a section for course 1, then a section
for course 2 that doesn't clash with it, and so on. If a section clashes,
skip it immediately; that whole branch is never explored. Courses with the
fewest sections are placed first so dead ends show up early. A safety cap of
5000 results keeps the app responsive.

**Scoring (0–100).** Each active preference produces a value from 0 to 1:

| Preference | Weight | How it is measured |
|---|---|---|
| Morning / Evening | 30 | Per class: 1 if fully in the preferred half of the day, 0.5 around midday, 0 otherwise. Averaged over classes. |
| Preferred instructors | 30 | Share of courses taught by a preferred instructor (only counting courses where one was available). |
| Max days | 20 | 1 if within the limit, minus 0.5 per extra day. |
| Minimize gaps | 20 | 1 − (weekly waiting time ÷ 10 hours). |

The final score is the **weighted average of the active preferences only**,
so if a student only cares about mornings, that preference counts for the
full 100. Ties are broken by fewer days on campus, then fewer gaps.

**When nothing fits.** For every pair of courses, check whether *every*
section of one overlaps *every* section of the other; those pairs are
reported as the cause. Then the generator runs again once per course with
that course removed, and the options that work are listed as alternatives.

## Team

Maryam Ali Bazzal & Mohamad Shouman. See [TEAM.md](TEAM.md) for who owns
which files, the GitHub workflow, and the presentation split.

## 5-minute presentation plan

| Time | What to show |
|---|---|
| 0:00 – 0:45 | The problem: building a schedule by hand with many sections is slow and error-prone. |
| 0:45 – 2:15 | Live demo: **Load demo data** → choose **Morning** + a preferred instructor → **Generate** → walk through schedules with the arrows, point at the score chips. |
| 2:15 – 3:00 | **⋮ → Load conflict demo** → Generate → show the clash (CSCI 250 ⚡ PHYS 220) and open an alternative. |
| 3:00 – 4:30 | Code walkthrough: `conflictsWith` in `models.dart`, `_search` (backtracking) and `score` in `scheduler.dart`, then `WeekGrid` for how the GUI is drawn. |
| 4:30 – 5:00 | Show the tests (`flutter test`), questions. |

Have the app already running in Android Studio or VS Code before your turn.
