# CareSync — Flutter app

Flutter implementation of the CareSync Penpot design (390×950 mobile boards). Built with Flutter 3.50.1 / Dart 3.14.0; other stable versions should work.

## Setup

```sh
cd app
flutter pub get
flutter doctor          # Android SDK / browser tooling as needed
flutter run             # connected device or web
```

Useful builds:

```sh
flutter build apk --release      # app/build/app/outputs/flutter-apk/app-release.apk
flutter build web --release      # app/build/web (serve with any static server)
flutter analyze                  # no errors; a few Flutter 3.50 deprecation infos
flutter test
```

The project includes `android/` and `web/` runners. Fonts (Inter Tight + Manrope) are bundled under `assets/fonts/` and declared in `pubspec.yaml`.

## Screens

| Penpot board | Flutter screen | Route |
|---|---|---|
| Home | `lib/features/home/home_screen.dart` | `/` |
| Medicines | `lib/features/medicines/medicines_screen.dart` | `/medicines` |
| Medicine details | `lib/features/medicines/medicine_details_screen.dart` | `/medicines/details` |
| Medical timeline | `lib/features/timeline/medical_timeline_screen.dart` | `/timeline` |
| Emergency card | `lib/features/emergency/emergency_card_screen.dart` | `/emergency` |
| Reminders | `lib/features/reminders/reminders_screen.dart` | `/reminders` |
| Medicine info | `lib/features/medicine_info/medicine_info_screen.dart` | `/medicine-info` |
| (no board) | `lib/features/explore/explore_screen.dart` | `/explore` |

Bottom nav maps Home `/`, Medicines `/medicines`, Records `/timeline`, Explore `/explore`.

## Design system

Penpot has no named color/typography styles or tokens, so the theme was derived from the shapes:

- `lib/app/theme/colors.dart` — navy `#1A2E44` palette, `#E1EDFE` screen fill, gradients.
- `lib/app/theme/app_theme.dart` — `CareSyncTypography` (Manrope display, Inter Tight body), `CareSyncSpacing`, `CareSyncRadius`, `CareSyncShadow`, `CareSyncGradients`.
- Shared widgets in `lib/app/widgets/`: `CareSyncCard` (standard/raised/hero), `CareSyncButton` (dark gradient pill/outline), `CareSyncChip`, `CareSyncHeader`, `CareSyncNavBar`.

## Current state / caveats

- Static UI only. No data layer, state management, notifications, scanner, maps, or backend yet.
- Sample copy is hard-coded ("Your Name", "Penicillin", "Dr. Maya Chen", etc.).
- Icons are Material placeholders; Penpot SVGs have not been exported (`flutter_svg` is already a dependency).
- Layout is being aligned element-by-element; small text-metric differences between Flutter and Penpot remain.
- The Android APK is debug-signed — fine for testing, not for Play Store. No signing keys are in the repo.
- Refill management is out of scope even though Penpot contains a refill card. The "severe reaction" emergency highlight still needs a real critical color token.
- Accessibility: some Penpot text is ~8.5px / low contrast; re-check WCAG AA before release.

## Releases

Alpha builds are published on the [GitHub Releases page](https://github.com/zaynab-raza/CareSync/releases). Binaries are never committed to the repo.
