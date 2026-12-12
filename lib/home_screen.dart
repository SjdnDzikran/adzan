import 'dart:async';

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'alarm_service.dart';
import 'prayer_bento.dart';
import 'prayer_service.dart';
import 'scene.dart';
import 'theme.dart';

enum _Phase { checking, needsPermission, active }

/// The whole app: one screen. A picture of the current prayer period on top,
/// and a paper sheet below it holding either:
/// - notifications not allowed: one line of copy and one button, or
/// - allowed: the next prayer and today's times.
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
    final s = _schedule;
    final period = _phase == _Phase.active && s != null
        ? s.period
        : periodByHour(DateTime.now());
    final bottom = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Scene.isDark(period)
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: const Color(0x00000000),
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: const Color(0x00000000),
            ),
      child: Scaffold(
        backgroundColor: Palette.paper,
        body: _phase == _Phase.checking
            ? const SizedBox.shrink()
            : Column(
                children: [
                  // The picture fills whatever the content leaves, right up
                  // behind the status bar. The paper sheet below laps over its
                  // bottom edge with rounded corners.
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Scene(period: period),
                        const Positioned(
                          left: 0,
                          right: 0,
                          bottom: -1,
                          height: _sheetRadius + 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Palette.paper,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(_sheetRadius),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 450),
                    curve: easeOut,
                    alignment: Alignment.topCenter,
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
                      child: Padding(
                        key: ValueKey(_phase),
                        // Clear of the gesture bar or home indicator, and
                        // never closer than 44 to the bottom edge.
                        padding: EdgeInsets.only(
                          bottom: bottom + 10 < 44 ? 44 : bottom + 10,
                        ),
                        child: _phase == _Phase.needsPermission
                            ? _PermissionView(busy: _busy, onAllow: _allow)
                            : _ActiveView(
                                schedule: s,
                                failed: _loadFailed,
                                onRetry: _loadAndSchedule,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

const _sheetRadius = 28.0;

class _PermissionView extends StatelessWidget {
  const _PermissionView({required this.busy, required this.onAllow});

  final bool busy;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 4, 28, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
        padding: const EdgeInsets.fromLTRB(28, 4, 28, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (next != null)
            // When a prayer's time arrives the next one takes the big tile.
            // A new key makes the grid fade out and deal itself in again.
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: easeOut,
              switchOutCurve: easeOut,
              child: PrayerBento(
                key: ValueKey(next.time),
                day: s.dayOf(next),
                next: next,
                now: s.now,
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Alarms are on. Nothing to set.',
            style: allo(14, color: Palette.dim),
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
