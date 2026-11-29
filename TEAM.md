# Team & Workflow

**Team:** Maryam Ali Bazzal · Mohamad Shouman

## Who owns what

The work is split so that each member owns both **logic** and **GUI** code
(about 1,100 lines each), and can present and explain their own part.

### Maryam: schedule engine & results screen

| File | What it does |
|---|---|
| `lib/models/models.dart` | Data classes: Course, Section, Preferences, Schedule; the conflict check |
| `lib/logic/scheduler.dart` | Backtracking generation, scoring out of 100, conflict detection, alternatives |
| `lib/ui/results_panel.dart` | Score badge, schedule navigation, conflict & alternatives view |
| `lib/ui/week_grid.dart` | The weekly calendar drawing |
| `test/scheduler_test.dart` | Unit tests for the logic |

### Mohamad: data entry, preferences & app layout

| File | What it does |
|---|---|
| `lib/main.dart` | App entry and theme (light / dark) |
| `lib/ui/home_page.dart` | Responsive single screen: side-by-side on laptop, tabs on phone |
| `lib/ui/courses_panel.dart` | Courses & sections list |
| `lib/ui/dialogs.dart` | Add / edit course and section dialogs (time picker, day chips, validation) |
| `lib/ui/preferences_panel.dart` | Preferences card and Generate button |
| `lib/ui/palette.dart` | Course colors |
| `lib/state/app_state.dart` | App state that connects the UI to the scheduler |
| `lib/data/demo_data.dart` | Demo semester and conflict demo |
| `test/widget_test.dart` | End-to-end UI tests |

**Shared contract:** both sides depend on the classes in `models.dart`.
Changes to that file are agreed together before merging.

## GitHub workflow

- One repository: `jadwali`, owned by Maryam, with Mohamad added as a
  **collaborator** (Settings → Collaborators). Both push from their **own
  GitHub accounts**, so GitHub → Insights → Contributors shows each person's work.
- `main` always runs without errors.
- Each person works on their own branch, then opens a **Pull Request** that
  the other reviews before merging:
  - `maryam/scheduler`, `maryam/results-ui`
  - `mohamad/input-ui`, `mohamad/preferences`
- Before opening a PR: run `flutter analyze` and `flutter test`.

## Presentation split (5 minutes)

| Time | Who | What |
|---|---|---|
| 0:00 – 0:30 | Maryam | The problem and the idea |
| 0:30 – 1:45 | Mohamad | Demo: load data, add a section, set preferences, generate |
| 1:45 – 2:30 | Maryam | Browse schedules, score chips, conflict demo + alternatives |
| 2:30 – 3:45 | Maryam | Code: `conflictsWith`, `_search` (backtracking), `score` |
| 3:45 – 4:45 | Mohamad | Code: `home_page.dart` responsive layout, section dialog, `AppState` |
| 4:45 – 5:00 | Both | Questions |
