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
├── CONTRIBUTING.md
└── TEST_CHECKLIST.md   # interactive QA checklist
```

## Team

CareSync is developed collaboratively by two team members. See [Work Division](docs/WORK_DIVISION.md) for module responsibilities and [Contributing](CONTRIBUTING.md) for the branch/PR workflow (`main` stable, `dev` integration, `feature/<name>` for tasks).

## Testing

Use the [interactive test checklist](TEST_CHECKLIST.md) before final handoff. It covers build checks, navigation, all Member 2 features (medicines, dose tracking, adherence, expiry, reminders, emergency card, health log), persistence and smoke checks for the remaining placeholders. Tick each box as it passes and record any issues at the bottom.

## Scope and Safety

CareSync is intended for organizing user-provided healthcare information and reminders. It is not a diagnostic tool and does not replace professional medical advice. Live pharmacy stock information will only be presented if a reliable data source is available.
