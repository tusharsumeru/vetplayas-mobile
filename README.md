# Digitail (VetPlayas)

A Flutter mobile app for pet owners to manage their pets’ health, appointments, and diary—with support for vet clinics and localized content in English and Spanish.

---

## Features

### Authentication & onboarding
- **Login** – Email/password sign-in with language selector (EN/ES).
- **Sign up** – Registration with name, email, password, and language option.
- **Notification permission** – Optional screen to request notification permission with localized copy (title, description, benefits, buttons).
- **Splash & logo** – Logo screen and splash with paw + “VetPlayas” branding.

### Main navigation (bottom bar)
- **Home** – Dashboard with upcoming appointments, requires attention, latest visit, diary quick actions, and learning.
- **Pets** – List of pets with profile, diary, and records per pet.
- **Add (center)** – Quick-action menu: **Appointment**, **Add Diary**, **Chat** (placeholder), **Add Pet**. In-screen overlay with close (X) that works from the nav bar.
- **Appointments** – List, filters (all / upcoming / past / cancelled), and “Add appointment”.
- **Settings** – Account and preferences.

### Appointments
- **List** – Appointments with **View** and **Edit** (localized).
- **View** – Appointment details: date, time, type, clinic, reason for visit, medical history (localized).
- **Book appointment** – Multi-step: pet, owner details, appointment details (clinic, type, date, time), reason for visit, medical history. Validation and localized labels/errors.
- **Edit appointment** – Same flow as book; clinic and appointment type load correctly (including when clinic services or names differ slightly). Success/error messages localized.

### Pets
- **Pet list** – All pets; tap to open profile.
- **Add pet** – Form with name, species, breed, optional fields (colour, blood type, marks, microchip, passport, insurance, etc.). Localized.
- **Pet profile** – View pet info, diary, and records.
- **Edit pet profile** – Update pet details and photo (image picker). Localized.

### Diary
- **Add diary** – “Add Diary” (localized); choose pet, category (General, Medical, Weight, Temperature, etc.), title, notes, optional files/photos. Single-line title with smaller font when needed.
- **Diary list & details** – Entries per pet; view and edit diary entries. Localized.

### Settings
- **Account** – Header and version text.
- **Preferences** – Tiles: Activity, Pets, Personal details, Change password, Language, Formats, Notifications, Discover clinics, Payment.
- **Personal details** – Name, email, language, currency, role; change password; delete account. All copy localized.
- **Change password** – Current/new/confirm password; localized.
- **Language** – Bottom sheet: English / Spanish (labels localized, e.g. “Inglés” / “Español” when app is in Spanish).
- **Formats** – Date/time/unit preferences (if implemented).
- **Notifications** – Enable/disable per device; token status; button state updates correctly after enable/disable. Localized.
- **Discover clinics** – Clinic discovery (if implemented).
- **About** – Share Digitail, Email us, Account deletion request, Privacy policy.
- **Log out** – Sign out and return to login.

### Notifications
- **Firebase Cloud Messaging** – Push handling in foreground and background.
- **Local notifications** – Foreground messages shown via `flutter_local_notifications` (expandable body with `BigTextStyleInformation`).
- **Payload** – Title/body from `notification` or `data`; optional `type` shown in title.

### Localization (l10n)
- **Languages** – English (en), Spanish (es).
- **ARB** – `assets/lang/en.arb`, `assets/lang/es.arb`; generated code in `lib/generated/`.
- **Wired screens** – Login, signup, notification permission, home, appointments (list/view/book/edit), diary (add/detail), pets (add/edit/profile), settings (all sub-screens), language selector. App title and nav labels follow locale.

### UI/UX details
- **Paw logo** – Reusable `PawLogo` (splash, logo, login, signup) in a row with “VetPlayas”.
- **Clamping scroll** – Used on signup and other scroll views to avoid overscroll.
- **Light theme only** – Forced light mode.

---

## Tech stack

| Area            | Technology / package                         |
|-----------------|----------------------------------------------|
| Framework       | Flutter (SDK ^3.8.1)                         |
| Localization    | `flutter_localizations`, `intl`, ARB + gen-l10n |
| Backend / API   | HTTP (`http`); actions in `lib/actions/`     |
| Auth / storage  | `shared_preferences` (e.g. tokens)           |
| Push & local    | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` |
| Permissions     | `permission_handler`                         |
| Media           | `image_picker`, `file_picker`                |
| Other           | `flutter_svg`, `share_plus`, `device_info_plus`, `flutter_sticky_header` |

---

## Project structure (high level)

```
lib/
├── main.dart                    # App entry, Firebase, locale, routes
├── actions/                     # API & business logic
├── components/                  # UI components
│   ├── add_pet/
│   ├── appointment/             # Booking, list, view
│   ├── diary/
│   ├── home/
│   ├── login/
│   ├── main_screen/             # Add-options menu
│   ├── pet_history/             # Pet list, profile, edit
│   ├── reusable/                # Paw logo, cards, dropdowns
│   └── settings/                # All settings screens
├── generated/                   # l10n (S, SEn, SEs)
├── login/                       # Login & signup screens
├── main_screen/                 # Tabs: home, pets, add, appointments, settings
├── models/
├── notification_permission/
├── notifications/               # Local notification helper
├── splash_screen/
└── utils/
assets/
├── icons/                       # e.g. paw.svg
└── lang/                        # en.arb, es.arb
```

---

## Getting started

### Prerequisites
- Flutter SDK ^3.8.1
- Firebase project (for FCM; app can run without it with reduced push support)

### Setup
1. Clone the repo and open the project.
2. Run `flutter pub get`.
3. Add Firebase config (e.g. `google-services.json` / `GoogleService-Info.plist`) if using push.
4. Generate l10n: `flutter gen-l10n` (or rely on `generate: true` in `pubspec.yaml`).

### Run
- **Debug:** `flutter run`
- **Release:** `flutter run --release` (or build for iOS/Android as needed)

### Routes (from `main.dart`)
- `/logo` – Logo screen  
- `/splash` – Splash screen  
- `/login` – Login  
- `/signup` – Sign up  
- `/notification-permission` – Notification permission  
- `/home` – Main app (bottom nav)

---

## Version

- **App version** – 1.0.0+1 (from `pubspec.yaml`).  
- **Version label in Settings** – e.g. “VERSION NUMBER 2.7.26” (from l10n).

---

For Flutter and tooling help, see the [Flutter documentation](https://docs.flutter.dev/).
