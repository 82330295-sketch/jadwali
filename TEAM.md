# Team & Workflow

**Team:** Mariam Ali Bazzal · Mohammad Shouman

## Who owns what

The code follows the structure used in CSCI410 (`main.dart` → `home.dart` → model
files). Each member owns both **logic** and **GUI** code (about 850–930 lines each)
and can present and explain their own part.

### Mariam: data classes, schedule logic & results

| File | What it does |
|---|---|
| `lib/course.dart` | `Section`, `Course` and `Preferences` classes; `conflictsWith`; `formatTime` |
| `lib/scheduler.dart` | Backtracking generation, score out of 100, clashing courses, alternatives |
| `lib/schedule_grid.dart` | The colored weekly grid (Row / Column / Container) |
| `lib/results.dart` | Score badge, arrows between schedules, clash view and alternatives |
| `test/scheduler_test.dart` | Unit tests for the logic |

### Mohammad: the page, data entry & preferences

| File | What it does |
|---|---|
| `lib/main.dart` | `MyApp` and `MaterialApp` |
| `lib/home.dart` | The one page: all the state, `setState` methods, AppBar, Generate button |
| `lib/course_form.dart` | `CourseCard`, add-course and add-section dialogs |
| `lib/preferences.dart` | Radio buttons, doctor checkboxes, max-days dropdown, fewer-gaps checkbox |
| `lib/demo_data.dart` | Demo semester and conflict demo |
| `test/widget_test.dart` | Tests that tap through the app |

**Shared contract:** both sides depend on the classes in `course.dart`.
Changes to that file are agreed together before merging.

## GitHub workflow

- One repository: `jadwali`, owned by Mariam, with Mohammad added as a
  **collaborator** (Settings → Collaborators). Both push from their **own
  GitHub accounts**, so GitHub → Insights → Contributors shows each person's work.
- `main` always runs without errors.
- Each person works on their own branch, then opens a **Pull Request** that
  the other reviews before merging.
- Before opening a PR: run `flutter analyze` and `flutter test`.

## Presentation split (5 minutes)

| Time | Who | What |
|---|---|---|
| 0:00 – 0:30 | Mariam | The problem and the idea |
| 0:30 – 1:45 | Mohammad | Demo: load data, add a section, set preferences, generate |
| 1:45 – 2:30 | Mariam | Browse schedules with the arrows, score details, conflict demo + alternatives |
| 2:30 – 3:45 | Mariam | Code: `conflictsWith`, `_search` (backtracking), `scoreSchedule` |
| 3:45 – 4:45 | Mohammad | Code: `_HomeState` and `setState`, `SectionDialog`, `PreferencesCard` callbacks |
| 4:45 – 5:00 | Both | Questions |
