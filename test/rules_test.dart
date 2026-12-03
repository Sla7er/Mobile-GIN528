import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/logic/rules.dart';
import 'package:pocket_pantry/models/item.dart';

Item makeItem(String name, DateTime expiry) {
  return Item(id: name + expiry.toString(), name: name, expiry: expiry, location: 'Fridge');
}

void main() {
  final today = DateTime(2026, 12, 3);

  group('statusFor', () {
    test('-1 day is Expired', () {
      expect(statusFor(-1), Status.expired);
    });
    test('0 days is Soon', () {
      expect(statusFor(0), Status.soon);
    });
    test('5 days is Soon (threshold)', () {
      expect(statusFor(5), Status.soon);
    });
    test('6 days is OK', () {
      expect(statusFor(6), Status.ok);
    });
  });

  group('sortItems', () {
    test('sorts by name A-Z, ignoring case', () {
      final items = [
        makeItem('rice', today),
        makeItem('Apples', today),
        makeItem('milk', today),
        makeItem('Bread', today),
      ];
      final names = sortItems(items).map((i) => i.name).toList();
      expect(names, ['Apples', 'Bread', 'milk', 'rice']);
    });
    test('same name: fewest days left first', () {
      final later = makeItem('Milk', DateTime(2026, 12, 10));
      final sooner = makeItem('milk', DateTime(2026, 12, 4));
      final sorted = sortItems([later, sooner]);
      expect(sorted.first, sooner);
      expect(sorted.last, later);
    });
  });

  group('daysLeft', () {
    test('ignores time of day', () {
      final lateToday = DateTime(2026, 12, 3, 23, 0);
      final earlyTomorrow = DateTime(2026, 12, 4, 1, 0);
      expect(daysLeft(earlyTomorrow, today: lateToday), 1);
    });
    test('past date is negative', () {
      expect(daysLeft(DateTime(2026, 12, 1), today: today), -2);
    });
  });

  group('daysText', () {
    test('future', () {
      expect(daysText(3), '3 days left');
    });
    test('today', () {
      expect(daysText(0), 'Expires today');
    });
    test('expired', () {
      expect(daysText(-2), 'Expired 2 days ago');
    });
  });
}
