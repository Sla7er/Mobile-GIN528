import '../models/item.dart';

// Rule A: last digit of ID is 3 -> 5 days
const int soonThreshold = 5;

// Rule C: extra field is the storage location
const List<String> storageLocations = ['Fridge', 'Freezer', 'Pantry'];

enum Status { expired, soon, ok }

// Whole days from today to the expiry date (time of day is ignored).
// UTC is used so daylight saving changes don't give 23-hour days.
int daysLeft(DateTime expiry, {DateTime? today}) {
  final now = today ?? DateTime.now();
  final start = DateTime.utc(now.year, now.month, now.day);
  final end = DateTime.utc(expiry.year, expiry.month, expiry.day);
  return end.difference(start).inDays;
}

Status statusFor(int days) {
  if (days < 0) return Status.expired;
  if (days <= soonThreshold) return Status.soon;
  return Status.ok;
}

String statusLabel(Status status) {
  switch (status) {
    case Status.expired:
      return 'Expired';
    case Status.soon:
      return 'Soon';
    case Status.ok:
      return 'OK';
  }
}

String daysText(int days) {
  if (days < -1) return 'Expired ${-days} days ago';
  if (days == -1) return 'Expired 1 day ago';
  if (days == 0) return 'Expires today';
  if (days == 1) return '1 day left';
  return '$days days left';
}

// Example: 2026-12-03
String formatDate(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

// Rule B: name A-Z (case-insensitive), same name -> fewest days left first
List<Item> sortItems(List<Item> items) {
  final sorted = List<Item>.from(items);
  sorted.sort((a, b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    if (byName != 0) return byName;
    // earlier expiry date = fewer days left
    return a.expiry.compareTo(b.expiry);
  });
  return sorted;
}
