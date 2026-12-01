# CareSync — Flutter app (generated from Penpot)

This `app/` directory was generated from the Penpot design file. Flutter SDK is not installed in the environment this was produced in; verify on your machine.

## First run

```sh
# 1. Make sure Flutter is installed (stable) — see ../docs/DEVELOPMENT_SETUP.md
flutter doctor

# 2. (Optional) turn this into a full Flutter project if you need android/, ios/, etc.
cd app
# flutter create .   # NOTE: reads pubspec, won't overwrite lib/

# 3. Add fonts (the Penpot design uses Inter Tight + Manrope — Google Fonts).
mkdir -p assets/fonts
# Download InterTight-*.ttf and Manrope-*.ttf from https://fonts.google.com into assets/fonts/
# (Regular / Medium 500 / SemiBold 600 / Bold 700 / ExtraBold 800)

# 4. Fetch packages + verify
flutter pub get
flutter analyze
flutter run
```

## What was converted

Penpot **390×950** mobile screens → Flutter widgets:

| Penpot board | Flutter screen | Route |
|---|---|---|
| Home | `lib/features/home/home_screen.dart` | `/` |
| Medicines | `lib/features/medicines/medicines_screen.dart` | `/medicines` |
| Medicine details | `lib/features/medicines/medicine_details_screen.dart` | `/medicines/details` |
| Medical timeline | `lib/features/timeline/medical_timeline_screen.dart` | `/timeline` |
| Emergency card | `lib/features/emergency/emergency_card_screen.dart` | `/emergency` |
| Reminders | `lib/features/reminders/reminders_screen.dart` | `/reminders` |
| Medicine info | `lib/features/medicine_info/medicine_info_screen.dart` | `/medicine-info` |

### Design system
- `lib/app/theme/colors.dart` — palette extracted from Penpot (most-used colors: `#1a2e44`, `#5b6b80`, `#ffffff`, `#e1edfe`, `#c9ddf4`, `#dce8f7`, `#9fb8d4`, `#afc6de`, `#233a52`, `#7f8fa3`).
- `lib/app/theme/app_theme.dart` — `ColorScheme`, `TextTheme`, spacing (`CareSyncSpacing.section = 18` "breathing room", `page = 20`), radius, fonts (**InterTight** body + **Manrope** display).
- Reusable widgets: `CareSyncCard`, `CareSyncButton`, `CareSyncChip`, `CareSyncNavBar`, `CareSyncHeader`.

## Honest caveats

- **Copy + structure are accurate** (read from Penpot layers); **layout is approximate**, not pixel-perfect. Half-pixel sizes (8.5/9.5px) are kept but Flutter text metrics differ from Penpot.
- **No data layer yet.** Screens are static. State management, local DB, notifications, etc. are still "To be finalized" in `../docs/ARCHITECTURE.md`. Hooks/TODOs are implicit.
- **No real assets.** Icons use Material `Icons.*`; Penpot shapes/images aren't exported. Export SVGs from Penpot for exact icons (`flutter_svg` is already in `pubspec`).
- **Sample placeholder data** from the Penpot file is hard-coded (e.g. "Your Name", "Penicillin", "Dr. Maya Chen"). Replace with real models.
- **Accessibility**: Penpot used ~8.5px text and light-gray on light contrast in places; re-check WCAG AA. Emergency "Severe reaction" needs a real highlight colour (see note in `emergency_card_screen.dart`).
- **Group 2 scope** (`../docs/WORK_DIVISION.md`): Medicines, reminders, dose tracking, adherence, expiry, emergency card, personal health log. Note Penpot's `refill-card` — **refill management is out of scope** per `../docs/FEATURES.md`.
