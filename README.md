# PocketPantry

A small Flutter app to keep track of food in your pantry and see what expires soon.
GIN528 Mobile Programming, Final Exam Part 1.

## Student

- **Name:** Elie Bou Assi
- **Student ID:** 202301353

## My personal rules

The rules come from my student ID **202301353**.

| Rule | How it is derived | Result |
|---|---|---|
| A. Soon threshold | Last digit is **3** | An item is **Soon** when it has **5 days or less** left |
| B. Sort order | Second-to-last digit is **5** (odd) | Sort by **name A–Z** (case-insensitive); same name → **fewest days left first** |
| C. Extra field | Digit sum 2+0+2+3+0+1+3+5+3 = **19**, and 19 % 3 = **1** | **Storage location** (Fridge / Freezer / Pantry), chosen from a dropdown |

Status of an item:
- **Expired** (red): the expiry date is in the past
- **Soon** (orange): 0 to 5 days left
- **OK** (green): more than 5 days left

## Features

- List of items sorted by rule B, with the count in the title and a message when the list is empty
- Add / edit form: name (required, max 40 characters), expiry date picker (no past dates when adding),
  storage location dropdown, optional barcode
- Barcode **Look up** using the Open Food Facts API: fills in the product name,
  shows "Product not found" or "No connection, try again"
- Detail screen with all fields, Edit, and Delete with a confirmation dialog
- Data is saved on the phone (shared_preferences), so it stays after closing the app

## Framework

**Flutter** (Dart). I chose it because:
- it is the main track of the course
- hot reload makes it fast to try changes
- one codebase runs on Android (and also iOS, web and desktop)

State is kept simple with `setState`: the list screen owns the items, the form returns an item
with `Navigator.pop`, and the detail screen gets `onSave` / `onDelete` callbacks.

## How to run

1. Install Flutter and start an Android emulator (or connect a phone)
2. In the project folder:

```
flutter pub get
flutter run
```

The release APK is built with `flutter build apk --release`
(output: `build/app/outputs/flutter-apk/app-release.apk`).

## How to test

```
flutter test
```

`test/rules_test.dart` has 11 unit tests for the rules:
- status at -1, 0, 5 and 6 days left (Expired / Soon / Soon / OK)
- sorting by name A–Z ignoring case, and the tie-break (same name → fewest days left first)
- days left ignores the time of day, and past dates give negative days
- the "days left" text

Barcodes for manual testing:
- `3017624010701` → found (Nutella)
- `2000000999917` → "Product not found"
- airplane mode on → "No connection, try again"

## Screenshots

| List | Add / Edit form | Details | Delete |
|---|---|---|---|
| <img src="screenshots/list.png" width="200"> | <img src="screenshots/form.png" width="200"> | <img src="screenshots/detail.png" width="200"> | <img src="screenshots/delete_dialog.png" width="200"> |

## Project structure

```
lib/main.dart                  app start, opens the list screen
lib/models/item.dart           Item class + toJson / fromJson
lib/logic/rules.dart           my 3 rules, status, days left, sorting
lib/data/storage.dart          save / load the list (shared_preferences)
lib/data/barcode_api.dart      product name lookup (Open Food Facts)
lib/widgets/status_chip.dart   colored Expired / Soon / OK label
lib/screens/list_screen.dart   home screen with the sorted list
lib/screens/form_screen.dart   add and edit form
lib/screens/detail_screen.dart item details, edit, delete
test/rules_test.dart           unit tests
```

## One improvement

**Expiry notifications:** use a local notifications package to remind the user
the day an item becomes "Soon", so they don't have to open the app to check.
