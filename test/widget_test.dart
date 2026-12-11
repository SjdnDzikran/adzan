import 'dart:convert';

import 'package:adzan/prayer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

String _day(String date, Map<String, String> t) => jsonEncode({
  'date': {
    'gregorian': {'date': date},
  },
  'meta': {'timezone': 'Asia/Jakarta'},
  'timings': t,
});

void main() {
  setUpAll(tzdata.initializeTimeZones);

  test('parses the five prayers in the API timezone, sorted, ignoring extras', () {
    final body =
        '{"code":200,"data":[${_day('02-12-2026', {'Fajr': '04:05 (WIB)', 'Sunrise': '05:28 (WIB)', 'Dhuhr': '11:42 (WIB)', 'Asr': '15:08 (WIB)', 'Maghrib': '17:55 (WIB)', 'Isha': '19:11 (WIB)'})},${_day('01-12-2026', {'Fajr': '04:04 (WIB)', 'Dhuhr': '11:41 (WIB)', 'Asr': '15:07 (WIB)', 'Maghrib': '17:54 (WIB)', 'Isha': '19:10 (WIB)'})}]}';

    final s = PrayerService().parse([body]);

    expect(s.prayers, hasLength(10));
    expect(s.location.name, 'Asia/Jakarta');
    expect(s.prayers.first.name, 'Subuh');
    expect(s.prayers.first.time.day, 1);
    expect(s.prayers.first.time.hour, 4);
    expect(s.prayers.first.time.minute, 4);
    expect(s.prayers.last.name, 'Isya');
    expect(s.prayers.last.time.toUtc().hour, 12); // 19:11 WIB is 12:11 UTC
    expect(s.prayers.map((p) => p.name).take(5), [
      'Subuh',
      'Dzuhur',
      'Ashar',
      'Maghrib',
      'Isya',
    ]);

    final secondDay = s.dayOf(s.prayers[7]);
    expect(secondDay, hasLength(5));
    expect(secondDay.every((p) => p.time.day == 2), isTrue);
  });
}
