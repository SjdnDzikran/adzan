import 'package:adzan/prayer_bento.dart';
import 'package:adzan/prayer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  List<Prayer> day() {
    final jkt = tz.getLocation('Asia/Jakarta');
    tz.TZDateTime at(int h, int m) => tz.TZDateTime(jkt, 2026, 12, 13, h, m);
    return [
      Prayer('Subuh', at(4, 5)),
      Prayer('Dzuhur', at(11, 42)),
      Prayer('Ashar', at(15, 8)),
      Prayer('Maghrib', at(17, 55)),
      Prayer('Isya', at(19, 11)),
    ];
  }

  Future<Map<String, Offset>> layout(WidgetTester t, int nextIndex) async {
    final d = day();
    await t.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: PrayerBento(
              day: d,
              next: d[nextIndex],
              now: d[nextIndex].time.subtract(const Duration(minutes: 30)),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return {for (final p in d) p.name: t.getTopLeft(find.text(p.name))};
  }

  testWidgets('the next prayer takes the big tile, the rest keep day order', (
    t,
  ) async {
    final maghrib = await layout(t, 3);
    // Big tile top-left; Isya, the one after, is last (bottom right).
    expect(find.text('Next prayer'), findsOneWidget);
    expect(maghrib['Maghrib']!.dx, lessThan(maghrib['Subuh']!.dx));
    expect(maghrib['Isya']!.dy, greaterThan(maghrib['Maghrib']!.dy + 150));
    expect(maghrib['Isya']!.dx, greaterThan(maghrib['Ashar']!.dx));

    final isya = await layout(t, 4);
    // Isya moves up into the big tile, Maghrib drops to the bottom right.
    expect(isya['Isya']!.dy, lessThan(isya['Subuh']!.dy + 40));
    expect(isya['Isya']!.dx, lessThan(isya['Subuh']!.dx));
    expect(isya['Maghrib']!.dy, greaterThan(isya['Isya']!.dy + 150));
    expect(isya['Maghrib']!.dx, greaterThan(isya['Ashar']!.dx));
  });
}
