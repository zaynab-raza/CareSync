# CareSync

**CareSync** is a personal healthcare management mobile application designed to keep medical information organized and easier to manage in one place.

## Problem

Personal medical information is often scattered across paper prescriptions, report files, medicine reminders, and appointment notes. This makes it difficult to find important information when it is needed.

## Proposed Solution

CareSync brings personal medical records, medicine schedules and reminders, appointment information, and healthcare discovery into one mobile application.

## Current status

The Flutter app now exists in [`app/`](app/) and has been published as an early **alpha**:

- [CareSync alpha 0.0.1](https://github.com/zaynab-raza/CareSync/releases/tag/v0.0.1-alpha.1) — Android APK (`0.0.1-alpha`, debug-signed, for testing only).
- The UI is being matched element-by-element to the Penpot design. The transferred design system (colors, typography, spacing, radii, shadows, gradients) lives in `app/lib/app/theme/`.
- This is **UI only**: screens are static, and there is no data layer, state management, notifications, scanning, maps, or backend yet.

## Planned Features

- Medical document vault with scanning and file upload
- Medicine records, schedules, reminders, and dose tracking
- Medicine expiry alerts
- Appointments and follow-up reminders
- Medical timeline
- Doctor-visit health summary
- Nearby clinics, hospitals, and pharmacies
- Emergency health card
- Optional personal health log

See [`docs/FEATURES.md`](docs/FEATURES.md) for the detailed scope and [`docs/WORK_DIVISION.md`](docs/WORK_DIVISION.md) for module ownership. Refill management is out of scope, and the app is not a diagnostic tool.

## Technology

- **Mobile:** Flutter
- **Language:** Dart
- **Design source:** Penpot (390×950 mobile boards)
- **Storage and backend:** to be finalized during development
- **Notifications, scanning, maps/location:** Flutter integrations to be selected and documented

## Getting started

```sh
git clone https://github.com/zaynab-raza/CareSync.git
cd CareSync/app
flutter pub get
flutter run          # or: flutter run -d chrome / flutter build apk --release
```

Flutter stable is required (the alpha was built with Flutter 3.50.1 / Dart 3.14.0). The project includes both `android/` and `web/` platform scaffolds. See [`app/README.md`](app/README.md) and [`docs/DEVELOPMENT_SETUP.md`](docs/DEVELOPMENT_SETUP.md) for details.

## Project structure

```text
CareSync/
├── app/                    # Flutter application
│   ├── lib/app/            # theme and shared widgets
│   ├── lib/features/       # screens (home, medicines, timeline, etc.)
│   ├── android/ web/       # platform runners
│   └── test/               # widget smoke test
├── docs/                   # project documentation
├── README.md
├── TEST_CHECKLIST.md
└── CONTRIBUTING.md
```

## Team

CareSync is developed collaboratively by two team members. See [Work Division](docs/WORK_DIVISION.md) for module responsibilities and [Contributing](CONTRIBUTING.md) for the branch/PR workflow (`main` stable, `dev` integration, `feature/<name>` for tasks).

## Testing

Use the interactive QA checklist below before final handoff. Tick each box as it passes and record issues at the bottom. The standalone copy lives in [TEST_CHECKLIST.md](TEST_CHECKLIST.md).

Interactive QA checklist. Tick a box (`- [x]`) as each case passes during final testing.
Add a note under any failed case with what you saw.

**Build under test:** web at `http://10.120.140.239:8080` (or the latest `flutter build web --release`).
**Branch:** `feature/member-2-medicines`. **Data:** stored in browser local storage via `shared_preferences`.


### 0. Setup / build

- [ ] `flutter pub get` completes
- [ ] `flutter analyze` → 0 errors (3 pre-existing deprecation infos are known)
- [ ] `flutter test` → all tests pass
- [ ] `flutter build web --release` succeeds
- [ ] App opens at the served URL with no blank screen

### 1. App shell & navigation

- [ ] Home renders; bottom nav shows Home / Medicines / Records / Explore
- [ ] Tapping each bottom-nav item opens the right screen
- [ ] Back button works on Reminders, Emergency card, Medicine info, Health log, Medicine details
- [ ] Medicines → "More" shortcuts open Reminders, Emergency card and Health log
- [ ] No render errors / red error banner in any screen

### 2. Member 2 — Medicine records

- [ ] Add medicine with required name only (defaults save correctly)
- [ ] Add medicine with all fields: strength, form, dosage, instructions, times, expiry, amount, prescriber
- [ ] Schedule parsing accepts `8:00 AM, 9:00 PM` and creates the right dose times
- [ ] Search filters medicines by name / instructions
- [ ] Filter chips work: All / Today / Active / Expired
- [ ] Tap a medicine → details screen shows its own saved data
- [ ] Edit medicine → changes appear in list and details
- [ ] Delete medicine → removed from list, home and reminders
- [ ] Mark a medicine inactive → it no longer appears under "Active"
- [ ] Expiry within 14 days appears in the Expiry alerts card
- [ ] Empty states show when there are no medicines

### 3. Member 2 — Dose tracking

- [ ] Today's doses are generated from each medicine's schedule times
- [ ] Doses are sorted by time
- [ ] "Take now" button marks a dose **Taken** (icon changes, no longer actionable)
- [ ] "Skip" marks a dose **Skipped**
- [ ] "Snooze 15 min" marks **Snoozed** and moves the time forward 15 minutes
- [ ] Same dose actions work from Medicine details
- [ ] Home "Next dose" shows the next pending real dose (not sample data)
- [ ] Home "Mark as taken" updates the dose everywhere
- [ ] Home with no doses shows the "No doses scheduled" state + Add medicine button
- [ ] 7-day adherence percentage updates after marking doses
- [ ] Dose history survives a page reload

### 4. Member 2 — Reminders

- [ ] Medicine reminders list appears for medicines with schedule times
- [ ] Reminders toggle on/off per medicine and persists
- [ ] Add custom reminder with title, note, date and time
- [ ] Custom reminder appears in "Other reminders"
- [ ] Checking a custom reminder marks it done (strikethrough)
- [ ] Deleting a custom reminder removes it
- [ ] Empty state shows when there are no custom reminders
- [ ] A medicine with no schedule does not appear under medicine reminders

### 5. Member 2 — Emergency card

- [ ] Fresh install shows "No emergency card yet" + setup button
- [ ] Create card with name, DOB, blood type, height, weight, insurance, policy
- [ ] Add allergies, conditions, medications and contacts (comma-separated)
- [ ] Allergies render as the dark, standout critical card
- [ ] Edit card updates all sections
- [ ] Empty sections show "Not set" / "None recorded" correctly
- [ ] Card data survives page reload

### 6. Member 2 — Health log

- [ ] Add a reading of each type: Blood pressure, Temperature, Weight, Glucose
- [ ] Optional note saves with the reading
- [ ] Timestamp is shown
- [ ] Delete a reading
- [ ] Empty state shows when no readings exist
- [ ] Readings survive page reload

### 7. Persistence & edge cases

- [ ] Reload the page: all medicines, doses, reminders, emergency card and readings remain
- [ ] Deleting a medicine removes its doses and its reminders
- [ ] Clearing browser site data returns the app to clean empty states
- [ ] Rapid add/delete does not crash or duplicate rows
- [ ] Long medicine names do not break layout / overflow

### 8. Member 1 areas (smoke only — still placeholders, not implemented)

- [ ] Medical Timeline screen opens and renders without errors
- [ ] Explore screen opens and renders without errors
- [ ] Records / vault cards on Home render without errors

### 9. Theme palette (new)

- [ ] Main background is Ice Blue `#E7F0FA` (not the old pale blue)
- [ ] Cards, modals and input fields are Pure White `#FFFFFF`
- [ ] Headers, primary buttons and navigation icons are Deep Navy `#172C40`
- [ ] Selected tabs / filter chips use Soft Periwinkle `#DCE9F8` with navy text
- [ ] Unselected chips are white with a soft highlight border
- [ ] Active bottom-nav tile background is Soft Periwinkle
- [ ] Marked-as-taken doses, adherence % and health-log types show Medical Teal `#5B9C94`
- [ ] Shadows and dark gradients use the navy tint, no black

### 10. Known limits (not bugs to test)

- Reminders are in-app only — no OS push notifications yet
- No cloud backup / sync — data is local to this browser/device
- Health log records readings only; no medical interpretation
- Refill management is out of scope
- Member 1 features (document vault, timeline, discovery, doctor summary) are not implemented yet


**Result:** Passed ___ / Failed ___ / Not tested ___
**Notes / issues found:**
-

## Scope and Safety

CareSync is intended for organizing user-provided healthcare information and reminders. It is not a diagnostic tool and does not replace professional medical advice. Live pharmacy stock information will only be presented if a reliable data source is available.
