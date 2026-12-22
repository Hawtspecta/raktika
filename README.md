# Avvare Concept Demo (Flutter)

A student **concept demo** built for an Application Developer Intern interview at Raktika (RootNova Technologies, Mumbai). It walks through the three-step at-home urine hormone screening journey (*Take the Test → Get Results → Understand*) using Flutter, Firebase Authentication, and Cloud Firestore.

> **Disclaimer:** This is an independent concept demo, not an official Raktika product. No Raktika logo or images are used. All results are **simulated** and labeled **"Sample result, not a real reading."** This app never provides a diagnosis or claims lab accuracy.

---

## Screenshots

Rendered from the real Flutter widgets (`docs/auth.png` captured live on an Android 13 phone):

### Mobile flow

All 10 mobile screenshots are normalized to `390×844` so every card renders evenly:

| Welcome | Sign up / Log in | Consent | Home | Test instructions |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/welcome.png" width="165" alt="Welcome screen" /> | <img src="docs/auth.png" width="165" alt="Sign up screen" /> | <img src="docs/consent.png" width="165" alt="Consent screen" /> | <img src="docs/home.png" width="165" alt="Home screen" /> | <img src="docs/instructions.png" width="165" alt="Test instructions screen" /> |

| Test timer | Scan strip | Result | History | Profile |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/timer.png" width="165" alt="Test timer screen" /> | <img src="docs/scan.png" width="165" alt="Scan strip screen" /> | <img src="docs/result.png" width="165" alt="Result screen" /> | <img src="docs/history.png" width="165" alt="History screen" /> | <img src="docs/profile.png" width="165" alt="Profile screen" /> |

### Laptop / Web responsive view

<img src="docs/welcome_laptop.png" width="760" alt="Welcome screen on laptop width" />

---

## What is simulated & known limits

- **Strip reading is simulated:** No real computer-vision or hormone assay algorithm exists. `StripScannerService.simulateAnalysis()` waits briefly and randomly selects one qualitative demo state (`Sample A`, `Sample B`, or `Unreadable`). Every saved Firestore entry enforces `isSimulated: true`.
- **Timer duration is a placeholder:** `AvvareConstants.demoTimerDuration` is set to `15 seconds` for quick demos and labeled `"Placeholder demo duration"`.
- **Strip photos stay on device:** No Cloud Storage is used. Camera/gallery photos are only previewed locally on the phone.
- **No clinical thresholds or diagnosis:** Every result screen states: *"This is not a diagnosis. Talk to a doctor about your symptoms."*
- **iOS configuration:** iOS project settings (`Info.plist` camera/photo descriptions and `firebase_options.dart`) are configured, **but iOS was not built or tested** because development took place on Windows. To build on a Mac with Google Sign-In, also add `ios/Runner/GoogleService-Info.plist` and its `GIDClientID` / `REVERSED_CLIENT_ID` URL scheme to `ios/Runner/Info.plist`.
- **Android SDK path with spaces:** On Windows machines where the user folder contains spaces, `flutter doctor` warns that NDK tools may have issues; standard Dart/Android builds work unless an NDK-dependent plugin is added.

---

## Tech stack

- **Flutter** (stable `3.44.9`) & **Dart** (`3.12.2`, null safety)
- **Firebase Auth** (`firebase_auth` `7.2.0`) — email/password, password reset, and Google Sign-In (`google_sign_in` **v7** `7.2.0`)
- **Cloud Firestore** (`cloud_firestore` `7.3.0`) — no Cloud Storage
- **State management:** `flutter_riverpod` (`3.5.0`)
- **Routing:** `go_router` (`18.2.1`) with auth + consent redirect guard
- **Media:** `image_picker` (`1.2.4`) with Android lost-data recovery
- **Design:** `google_fonts` (`8.2.1` — `Libre Caslon Text` + `Hanken Grotesk`), `intl` (`0.20.2`), all tokens centralized in `lib/core/theme.dart` from `design.md`

---

## Folder structure

```text
lib/
  core/
    constants.dart          # Non-secret constants, placeholder timer, disclaimers
    router.dart             # GoRouter configuration & StatefulShellRoute tabs
    router_guard.dart       # Pure unit-testable redirect guard
    theme.dart              # All design.md colors, spacing, radii, typography
    widgets/
      avvare_icons.dart     # Custom Lucide-style outline icons (droplets, scan-line, sparkles)
      main_shell.dart       # Shared 3-tab bottom navigation bar
      shared_widgets.dart   # Reusable buttons, cards, inputs, headers, state views
  features/
    auth/                   # Welcome, Sign up/Log in, Google Sign-In v7, AuthRepository
    consent/                # Consent screen, ConsentRepository, Riverpod controller
    test/                   # Home, 4-step PageView instructions, countdown timer
    scan/                   # Camera/gallery picker, framing guide, simulated processor
    results/                # SampleState/TestResult model, ResultsRepository, ResultScreen
    history/                # Newest-first history screen with loading/empty/error states
    profile/                # Profile, logout, batch subcollection delete, account deletion
```

Widgets never call Firebase directly; all backend calls live in repositories accessed via Riverpod providers.

---

## Data model & Firestore rules

- `users/{uid}`: `displayName`, `email`, `consentAcceptedAt`, `consentVersion`, `createdAt`
- `users/{uid}/tests/{testId}`: `createdAt`, `sampleState` (`Sample A` | `Sample B` | `Unreadable`), `isSimulated` (`true`)

See [`firestore.rules`](firestore.rules): signed-in users can read/write **only** their own document and `tests` subcollection, with schema/value validation; everything else is denied.

Deleting user data explicitly deletes all `users/{uid}/tests` documents in batches (<= 400 per batch) before deleting `users/{uid}`, because Firestore does not cascade-delete subcollections. Account deletion handles `requires-recent-login` by prompting for password or Google re-authentication.

---

## Setup steps

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Create a Firebase project:**
   - Enable **Email/Password** and **Google** under Authentication → Sign-in method.
   - Create a **Cloud Firestore** database (production mode) and publish [`firestore.rules`](firestore.rules).
   - Register your Android debug **SHA-1** fingerprint for package `com.raktikademo.avvare_demo`:
     ```bash
     keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
     ```
3. **Generate local Firebase config** *(intentionally `.gitignore`d)*:
   ```bash
   firebase login
   flutterfire configure --project=<your-project-id> --platforms=android,ios --android-package-name=com.raktikademo.avvare_demo --ios-bundle-id=com.raktikademo.avvareDemo
   ```
4. **Run checks & tests:**
   ```bash
   flutter analyze
   flutter test
   ```
5. **Run on Android:**
   ```bash
   flutter run
   ```

---

## Tests included

- `test/router_guard_test.dart` — loading, signed-out, missing-consent, and consented routing rules
- `test/timer_test.dart` — `MM:SS` formatting, 1-second tick, progress, pause, and zero-completion
- `test/result_model_test.dart` — qualitative states, unknown fallback, `isSimulated: true` assertion, Firestore keys
- `test/widget_test.dart` — `WelcomeScreen` concept badge + 3 steps; `ResultScreen` mandatory disclaimers

---

## Design & interview materials

- Design tokens: [`design.md`](design.md)
