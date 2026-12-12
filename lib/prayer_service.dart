import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

/// One of the five daily prayers at a concrete moment.
class Prayer {
  const Prayer(this.name, this.time);

  final String name;
  final tz.TZDateTime time;
}

/// The five prayers we alarm for, keyed by the Aladhan API field name.
const prayerNames = <String, String>{
  'Fajr': 'Subuh',
  'Dhuhr': 'Dzuhur',
  'Asr': 'Ashar',
  'Maghrib': 'Maghrib',
  'Isha': 'Isya',
};

class PrayerSchedule {
  const PrayerSchedule(this.prayers, this.location);

  /// Every prayer from today through the end of next month, oldest first.
  final List<Prayer> prayers;
  final tz.Location location;

  tz.TZDateTime get now => tz.TZDateTime.now(location);

  /// The five prayers on the same calendar day as [p].
  List<Prayer> dayOf(Prayer p) => prayers
      .where(
        (q) =>
            q.time.year == p.time.year &&
            q.time.month == p.time.month &&
            q.time.day == p.time.day,
      )
      .toList();

  Prayer? get next {
    final n = now;
    for (final p in prayers) {
      if (p.time.isAfter(n)) return p;
    }
    return null;
  }

  /// Which of the five scenes fits the sky right now: the latest prayer that
  /// has begun. Subuh's dawn gives way to daylight about 90 minutes in, after
  /// sunrise, so the rest of the morning shows the Dzuhur scene.
  String get period {
    final n = now;
    Prayer? last;
    for (final p in prayers) {
      if (p.time.isAfter(n)) break;
      last = p;
    }
    if (last == null) return 'Isya';
    if (last.name == 'Subuh' &&
        n.difference(last.time) > const Duration(minutes: 90)) {
      return 'Dzuhur';
    }
    return last.name;
  }

  List<Prayer> upcoming(int max) {
    final n = now;
    return prayers.where((p) => p.time.isAfter(n)).take(max).toList();
  }
}

/// A rough [PrayerSchedule.period] from the clock alone, for before the
/// prayer times have loaded.
String periodByHour(DateTime t) {
  final h = t.hour + t.minute / 60;
  if (h < 4.5) return 'Isya';
  if (h < 6) return 'Subuh';
  if (h < 15) return 'Dzuhur';
  if (h < 18) return 'Ashar';
  if (h < 19) return 'Maghrib';
  return 'Isya';
}

/// Gets prayer times from the free Aladhan API (https://aladhan.com/prayer-times-api).
/// No key needed. Responses are cached so the app still works offline.
class PrayerService {
  static const _cacheKey = 'calendar_cache_v1';

  Future<PrayerSchedule> load() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final months = [
      DateTime(now.year, now.month),
      DateTime(now.year, now.month + 1),
    ];

    try {
      final pos = await _position();
      final bodies = <String>[];
      for (final m in months) {
        final uri = Uri.https(
          'api.aladhan.com',
          '/v1/calendar/${m.year}/${m.month}',
          {
            'latitude': pos.$1.toStringAsFixed(4),
            'longitude': pos.$2.toStringAsFixed(4),
            'method': '${_method(pos.$1, pos.$2)}',
          },
        );
        final res = await http.get(uri).timeout(const Duration(seconds: 15));
        if (res.statusCode != 200) throw Exception('Aladhan ${res.statusCode}');
        bodies.add(res.body);
      }
      await prefs.setString(_cacheKey, jsonEncode(bodies));
      return parse(bodies);
    } catch (_) {
      final cached = prefs.getString(_cacheKey);
      if (cached == null) rethrow;
      return parse((jsonDecode(cached) as List).cast<String>());
    }
  }

  /// Calculation authority. Aladhan's automatic pick is unreliable, so we
  /// choose: Kemenag RI (20) across Indonesia and its neighbours, which share
  /// the 20° Subuh angle, otherwise Muslim World League (3).
  static int _method(double lat, double lng) =>
      (lat > -11.5 && lat < 7.5 && lng > 94 && lng < 141.5) ? 20 : 3;

  /// GPS when allowed, otherwise a city-level guess from the IP address.
  Future<(double, double)> _position() async {
    try {
      return await _gps();
    } catch (_) {
      // Fall through to the IP lookup.
    }
    final res = await http
        .get(Uri.https('ipwho.is', '/'))
        .timeout(const Duration(seconds: 10));
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    return (
      (j['latitude'] as num).toDouble(),
      (j['longitude'] as num).toDouble(),
    );
  }

  Future<(double, double)> _gps() async {
    // Every step is capped: on some devices the location stack never answers.
    const wait = Duration(seconds: 10);
    if (await Geolocator.isLocationServiceEnabled().timeout(wait)) {
      var perm = await Geolocator.checkPermission().timeout(wait);
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission().timeout(
          const Duration(minutes: 1),
        );
      }
      if (perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse) {
        final p = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
          ),
        ).timeout(wait);
        return (p.latitude, p.longitude);
      }
    }
    throw StateError('Location unavailable');
  }

  /// Turns raw Aladhan `/v1/calendar` responses into one sorted schedule.
  PrayerSchedule parse(List<String> bodies) {
    final prayers = <Prayer>[];
    tz.Location? location;
    for (final body in bodies) {
      final days = (jsonDecode(body) as Map<String, dynamic>)['data'] as List;
      for (final d in days.cast<Map<String, dynamic>>()) {
        location ??= tz.getLocation(d['meta']['timezone'] as String);
        final date = (d['date']['gregorian']['date'] as String).split(
          '-',
        ); // DD-MM-YYYY
        final timings = d['timings'] as Map<String, dynamic>;
        for (final entry in prayerNames.entries) {
          final hm = (timings[entry.key] as String).substring(0, 5).split(':');
          prayers.add(
            Prayer(
              entry.value,
              tz.TZDateTime(
                location,
                int.parse(date[2]),
                int.parse(date[1]),
                int.parse(date[0]),
                int.parse(hm[0]),
                int.parse(hm[1]),
              ),
            ),
          );
        }
      }
    }
    prayers.sort((a, b) => a.time.compareTo(b.time));
    return PrayerSchedule(prayers, location ?? tz.local);
  }
}
