import 'package:material_ui/material_ui.dart';

import 'prayer_service.dart';
import 'theme.dart';

/// The five prayers as a bento grid. The next prayer is the big tile; the
/// other four keep their order of the day around it:
///
///   ┌──────────────┬───────┐
///   │              │   a   │
///   │     next     ├───────┤
///   │              │   b   │
///   ├──────────┬───┴───────┤
///   │    c     │     d     │
///   └──────────┴───────────┘
class PrayerBento extends StatefulWidget {
  const PrayerBento({
    super.key,
    required this.day,
    required this.next,
    required this.now,
  });

  /// The five prayers of the day the next prayer falls on.
  final List<Prayer> day;
  final Prayer next;
  final DateTime now;

  @override
  State<PrayerBento> createState() => _PrayerBentoState();
}

class _PrayerBentoState extends State<PrayerBento>
    with SingleTickerProviderStateMixin {
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  /// Tiles rise in one after another, 60ms apart, on Allo's ease-out.
  Widget _enter(int i, Widget child) {
    final start = i * 0.085;
    final anim = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, start + 0.6, curve: easeOut),
    );
    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) => Opacity(
        opacity: anim.value,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - anim.value)),
          child: Transform.scale(scale: 0.97 + 0.03 * anim.value, child: child),
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rest = widget.day.where((p) => !identical(p, widget.next)).toList();
    Widget small(int i, Prayer p) =>
        _enter(i + 1, _Tile(prayer: p, past: !p.time.isAfter(widget.now)));

    return LayoutBuilder(
      builder: (context, c) {
        const gap = 10.0;
        final w = c.maxWidth;
        final top = (w * 0.64).roundToDouble();
        final bottom = (w * 0.31).roundToDouble();
        return Column(
          children: [
            SizedBox(
              height: top,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: _enter(
                      0,
                      _Tile(prayer: widget.next, hero: true, now: widget.now),
                    ),
                  ),
                  const SizedBox(width: gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (rest.isNotEmpty) Expanded(child: small(0, rest[0])),
                        const SizedBox(height: gap),
                        if (rest.length > 1) Expanded(child: small(1, rest[1])),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: gap),
            SizedBox(
              height: bottom,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (rest.length > 2)
                    Expanded(flex: 2, child: small(2, rest[2])),
                  const SizedBox(width: gap),
                  if (rest.length > 3)
                    Expanded(flex: 3, child: small(3, rest[3])),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.prayer,
    this.hero = false,
    this.past = false,
    this.now,
  });

  final Prayer prayer;
  final bool hero;
  final bool past;
  final DateTime? now;

  /// Isya is the only night tile (the kids studying by lamplight), so it is
  /// the only one with light text.
  bool get _dark => prayer.name == 'Isya';

  static const _wash = {
    'Subuh': Color(0xFFE6E4F2),
    'Dzuhur': Color(0xFFF3F4F6),
    'Ashar': Color(0xFFF6EBD9),
    'Maghrib': Color(0xFFF7DDD0),
    'Isya': Color(0xFF2E3160),
  };

  @override
  Widget build(BuildContext context) {
    // Past prayers keep their artwork and only quiet their text.
    final base = _dark ? Palette.paper : Palette.ink;
    final ink = past ? base.withValues(alpha: 0.5) : base;
    final soft = base.withValues(alpha: past ? 0.42 : 0.62);
    final time = hm(prayer.time);

    return Semantics(
      label: hero
          ? 'Next prayer, ${prayer.name} at $time, in ${until(prayer.time.difference(now!))}'
          : '${prayer.name} at $time',
      excludeSemantics: true,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(hero ? 26 : 20),
          border: Border.all(color: Palette.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(hero ? 26 : 20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/tile_${prayer.name.toLowerCase()}.png',
                fit: BoxFit.cover,
                // The kids stand at the bottom; wide tiles crop backdrop.
                alignment: Alignment.bottomCenter,
                errorBuilder: (_, _, _) =>
                    ColoredBox(color: _wash[prayer.name] ?? Palette.paper),
              ),
              Padding(
                padding: EdgeInsets.all(hero ? 18 : 13),
                child: hero
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Next prayer',
                            style: allo(14, weight: 500, color: soft),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            prayer.name,
                            style: allo(
                              26,
                              weight: 680,
                              color: ink,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            time,
                            style: allo(
                              44,
                              weight: 700,
                              color: ink,
                              height: 1.05,
                              tracking: -1.2,
                            ),
                          ),
                          Text(
                            'in ${until(prayer.time.difference(now!))}',
                            style: allo(14, weight: 500, color: soft),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prayer.name,
                            style: allo(14, weight: 500, color: soft),
                          ),
                          Text(
                            time,
                            style: allo(
                              21,
                              weight: 560,
                              color: ink,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String hm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String until(Duration d) {
  final mins = (d.inSeconds / 60).ceil();
  if (mins < 60) return '$mins min';
  final h = mins ~/ 60, m = mins % 60;
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}
