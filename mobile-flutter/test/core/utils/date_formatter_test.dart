import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateFormatter.duration', () {
    test('formate en m:ss', () {
      expect(DateFormatter.duration(0), '0:00');
      expect(DateFormatter.duration(5400), '0:05');
      expect(DateFormatter.duration(65000), '1:05');
    });
  });

  group('DateFormatter.compact', () {
    final now = DateTime(2026, 12, 3, 12);

    test('du plus récent au plus ancien', () {
      expect(DateFormatter.compact(now.subtract(const Duration(seconds: 20)), now: now), 'maintenant');
      expect(DateFormatter.compact(now.subtract(const Duration(minutes: 5)), now: now), '5 min');
      expect(DateFormatter.compact(now.subtract(const Duration(hours: 3)), now: now), '3 h');
      expect(DateFormatter.compact(now.subtract(const Duration(days: 2)), now: now), '2 j');
      expect(DateFormatter.compact(now.subtract(const Duration(days: 14)), now: now), '2 sem');
    });
  });

  test('DateFormatter.monthYear', () {
    expect(DateFormatter.monthYear(DateTime(2026, 3, 14)), 'mars 2026');
  });

  test('DateFormatter.chatTime et dayLabel', () {
    final now = DateTime(2026, 12, 3, 18);
    expect(DateFormatter.chatTime(DateTime(2026, 12, 3, 9, 5), now: now), '09:05');
    expect(DateFormatter.chatTime(DateTime(2026, 12, 2, 9), now: now), 'Hier');
    expect(DateFormatter.chatTime(DateTime(2026, 11, 30, 9), now: now), 'Lundi');
    expect(DateFormatter.chatTime(DateTime(2026, 11, 1, 9), now: now), '01/11/26');
    expect(DateFormatter.dayLabel(DateTime(2026, 12, 1), now: now), 'Mardi 1 décembre 2026');
  });
}
