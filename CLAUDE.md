# PocketPantry: GIN528 Final Exam Part 1 (context for Claude Code)

## Who / what
- Student: Elie Bou Assi, ID 202301353, USEK GIN528 Mobile Programming (Prof. Charbel Fares).
- Part 1 take-home project: **deadline Thursday 3 Dec 2026, 9:30 AM (Beirut)**. Do NOT push after 9:30.
- Part 2 (in class, later): he must explain every line and may be asked to change the code live.
  **Explain every change in plain words before/after making it. Keep the code simple and course-style.**

## Personal rules (from ID 202301353)
- A. Soon threshold: last digit 3 → **5 days**
- B. Sort: second-to-last digit 5 (odd) → **by name A–Z (case-insensitive); same name → fewest days left first**
- C. Extra field: digit sum 19, 19 % 3 = 1 → **Storage location** (Fridge / Freezer / Pantry, dropdown, shown as the word)

## Decisions already made
- Flutter 3.47.9 / Dart 3.13.7 on Windows. Project at `C:\Users\Spick\dev\pocket_pantry` (package name `pocket_pantry`).
- State: **setState + Navigator results** (no Provider). The list screen owns the items; the form returns an Item with `Navigator.pop(context, item)`; the detail screen gets `onSave`/`onDelete` callbacks.
- Storage: **shared_preferences**, whole list saved as one JSON string under the key `items`.
- Packages: `http`, `shared_preferences` (already added).
- Java: `flutter config --jdk-dir "C:\Program Files\Android\Android Studio\jbr"` (system Java 26 is too new for Gradle).
- AndroidManifest: INTERNET permission needed above `<application>` (otherwise the barcode lookup fails in the release APK); label set to `PocketPantry`.

## File layout (code already written)
```
lib/main.dart                  MaterialApp → ListScreen
lib/models/item.dart           Item(id, name, expiry, location, barcode) + toJson/fromJson
lib/logic/rules.dart           soonThreshold=5, storageLocations, Status enum, daysLeft (UTC date-only),
                               statusFor, statusLabel, daysText, formatDate, sortItems
lib/data/storage.dart          Storage.load / Storage.save (shared_preferences + JSON)
lib/data/barcode_api.dart      fetchProductName(barcode): name, or null if not found; throws on no connection
lib/widgets/status_chip.dart   red Expired / orange Soon / green OK
lib/screens/list_screen.dart   title "PocketPantry (n)", "Your pantry is empty", sorted ListView, Add button
lib/screens/form_screen.dart   add/edit: name required ≤40, date picker (no past when adding),
                               location dropdown, barcode + Look up (spinner, button disabled,
                               "Product not found" / "No connection, try again")
lib/screens/detail_screen.dart all fields, Edit, Delete → dialog "Delete <name>?" Cancel/Delete
test/rules_test.dart           11 tests: status at -1, 0, 5, 6; sort A–Z + tie-break; daysLeft; daysText
```
`test/widget_test.dart` (default counter test) must be deleted.

## Status / remaining steps
1. [x] Delete widget_test.dart, copy in model/rules/tests → `flutter test` should show +11 passed → commit
2. [x] Start Android emulator (Device Manager), copy in the rest of lib/, `flutter run`
3. [ ] Walk through each screen's code; commit in stages (≥5 commits, clear messages) and push
4. [x] Test everything on the emulator: barcode 3017624010701 (found), 2000000999917 (not found; NOT 1234567890123, that one is OFF's "Test product API"), airplane mode (no connection), restart the app (data persists)
5. [x] README.md: name + ID, the 3 rules and how they were derived, framework + why (course's main track,
       hot reload, one codebase), how to run (`flutter pub get`, `flutter run`), how to test (`flutter test`),
       a screenshot of each screen, one improvement (e.g. expiry notifications / camera barcode scan)
6. [x] `flutter build apk --release` → build/app/outputs/flutter-apk/app-release.apk → Google Drive, link shared with anyone
7. [x] Screen recording ≤3 min showing every feature → Drive/YouTube unlisted
8. [ ] Submit at https://gin528-final-fall-2026.netlify.app/submit.html before 9:30 AM
