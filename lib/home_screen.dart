import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'alarm_service.dart';
import 'prayer_service.dart';
import 'theme.dart';

enum _Phase { checking, needsPermission, active }

/// The whole app: one screen, two looks.
/// - Notifications not allowed: the dawn background and one button.
/// - Allowed: the settled background, the next prayer and today's times.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.alarms});

  final AlarmService alarms;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _prayers = PrayerService();
  _Phase _phase = _Phase.checking;
  PrayerSchedule? _schedule;
  bool _loadFailed = false;
  bool _busy = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    // Keep the countdown honest. Minutes are the smallest unit we show.
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted && _phase == _Phase.active) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user may have toggled notifications in Settings, or days have passed.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final allowed = await widget.alarms.isAllowed();
    if (!mounted) return;
    if (!allowed) {
      setState(() => _phase = _Phase.needsPermission);
      return;
    }
    setState(() => _phase = _Phase.active);
    await _loadAndSchedule();
  }

  Future<void> _loadAndSchedule() async {
    try {
      final schedule = await _prayers.load();
      await widget.alarms.schedule(schedule);
      if (mounted) {
        setState(() {
          _schedule = schedule;
          _loadFailed = false;
        });
      }
    } catch (e, st) {
      debugPrint('Adzan load failed: $e\n$st');
      if (mounted) setState(() => _loadFailed = _schedule == null);
    }
  }

  Future<void> _allow() async {
    if (_busy) return;
    setState(() => _busy = true);
    final granted = await widget.alarms.requestPermission();
    if (!mounted) return;
    setState(() => _busy = false);
    if (granted) {
      setState(() => _phase = _Phase.active);
      await _loadAndSchedule();
    } else {
      // Denied once means the OS won't ask again. Send them to Settings.
      await Geolocator.openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = switch (_phase) {
      _Phase.checking => null,
      _Phase.needsPermission => 'assets/images/bg_permission.png',
      _Phase.active => 'assets/images/bg_active.png',
    };

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 700),
            switchInCurve: easeOut,
            switchOutCurve: easeOut,
            child: bg == null
                ? const ColoredBox(color: Palette.paper)
                : Image.asset(
                    bg,
                    key: ValueKey(bg),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
          ),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: easeOut,
              switchOutCurve: easeOut,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.02),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: switch (_phase) {
                _Phase.checking => const SizedBox.shrink(),
                _Phase.needsPermission => _PermissionView(
                  key: const ValueKey('p'),
                  busy: _busy,
                  onAllow: _allow,
                ),
                _Phase.active => _ActiveView(
                  key: const ValueKey('a'),
                  schedule: _schedule,
                  failed: _loadFailed,
                  onRetry: _loadAndSchedule,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionView extends StatelessWidget {
  const _PermissionView({super.key, required this.busy, required this.onAllow});

  final bool busy;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Text(
            'Let Adzan call you\nto prayer.',
            style: allo(36, weight: 640, height: 1.08, tracking: -0.6),
          ),
          const SizedBox(height: 14),
          Text(
            'Five gentle alarms a day, at Subuh, Dzuhur, Ashar, Maghrib and Isya. Nothing else.',
            style: allo(17, color: Palette.dim, height: 1.4),
          ),
          const SizedBox(height: 32),
          _PressableButton(
            label: busy ? 'One moment…' : 'Allow notifications',
            onTap: onAllow,
          ),
        ],
      ),
    );
  }
}

class _ActiveView extends StatelessWidget {
  const _ActiveView({
    super.key,
    required this.schedule,
    required this.failed,
    required this.onRetry,
  });

  final PrayerSchedule? schedule;
  final bool failed;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final s = schedule;
    if (s == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Text(
              failed
                  ? 'Couldn’t reach the prayer times.'
                  : 'Finding your prayer times…',
              style: allo(22, weight: 560),
            ),
            if (failed) ...[
              const SizedBox(height: 20),
              _PressableButton(label: 'Try again', onTap: onRetry),
            ],
          ],
        ),
      );
    }

    final next = s.next;
    final now = s.now;
    final today = s.today;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          if (next != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Next · ${next.name}',
                    style: allo(17, weight: 520, color: Palette.dim),
                  ),
                  Text(
                    _hm(next.time),
                    style: allo(76, weight: 700, height: 1.0, tracking: -2.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'in ${_until(next.time.difference(now))}',
                    style: allo(17, color: Palette.dim),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Palette.paper.withValues(alpha: 0.86),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Palette.line),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                children: [
                  for (var i = 0; i < today.length; i++)
                    _PrayerRow(
                      prayer: today[i],
                      isNext: identical(today[i], next),
                      isPast: !today[i].time.isAfter(now),
                      divider: i < today.length - 1,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              'Alarms are on. Nothing to set.',
              style: allo(14, color: Palette.dim),
            ),
          ),
        ],
      ),
    );
  }

  static String _hm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static String _until(Duration d) {
    final mins = (d.inSeconds / 60).ceil();
    if (mins < 60) return '$mins min';
    final h = mins ~/ 60, m = mins % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.isNext,
    required this.isPast,
    required this.divider,
  });

  final Prayer prayer;
  final bool isNext;
  final bool isPast;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final color = isPast ? Palette.dim : Palette.ink;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: divider
            ? const Border(bottom: BorderSide(color: Palette.rule, width: 0.5))
            : null,
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: easeOut,
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isNext ? Palette.spot : const Color(0x00000000),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              prayer.name,
              style: allo(19, weight: isNext ? 640 : 460, color: color),
            ),
          ),
          Text(
            _ActiveView._hm(prayer.time),
            style: allo(19, weight: isNext ? 640 : 460, color: color),
          ),
        ],
      ),
    );
  }
}

/// Pill button with a quick press-down scale (0.97), released on a strong ease-out.
class _PressableButton extends StatefulWidget {
  const _PressableButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<_PressableButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: Duration(milliseconds: _down ? 90 : 220),
          curve: easeOut,
          child: Container(
            width: double.infinity,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Palette.ink,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              widget.label,
              style: allo(18, weight: 600, color: Palette.paper),
            ),
          ),
        ),
      ),
    );
  }
}
