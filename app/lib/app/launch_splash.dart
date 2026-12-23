import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'theme.dart';

/// The launch sequence: the app mark fades and scales in,
/// holds, then scales up and fades as the screen underneath settles into place.
///
/// Two deliberate departures from the generated code:
///
/// * the hold in the middle waits for [ready] — the stored session having been
///   restored — so the sequence cannot reveal a half-built app, and cannot cut
///   itself short on a slow device;
/// * the backdrop comes from [paletteOf], so dark mode gets the app's own
///   background. The mark itself keeps its brand colours, exactly like the
///   launcher icon, which does not change with the theme either.
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({super.key, required this.ready, required this.child});

  /// True once the app is ready to be shown. The sequence holds until then.
  final bool ready;

  final Widget child;

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash> with TickerProviderStateMixin {
  /// The Figma timeline is 1800ms: 0–0.66 is the entrance and the hold, 0.66–1
  /// the exit. Split into two controllers so the hold can wait for [ready].
  static const _entranceFraction = 0.66;
  static const _entranceDuration = Duration(milliseconds: 1188);
  static const _exitDuration = Duration(milliseconds: 612);

  late final AnimationController _entrance;
  late final AnimationController _exit;
  late final AnimationController _home;

  final _ready = Completer<void>();
  bool _started = false;
  bool _reducedMotion = false;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(vsync: this, duration: _entranceDuration);
    _exit = AnimationController(vsync: this, duration: _exitDuration);
    _home = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));
    if (widget.ready) _ready.complete();
  }

  @override
  void didUpdateWidget(covariant LaunchSplash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ready && !_ready.isCompleted) _ready.complete();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    unawaited(_run());
  }

  Future<void> _run() async {
    if (_reducedMotion) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
    } else {
      try {
        await _entrance.forward().orCancel;
      } on TickerCanceled {
        return;
      }
    }

    // If the app is never ready this simply never returns; nothing is leaked,
    // and the splash is the right thing to be looking at.
    await _ready.future;
    if (!mounted) return;

    if (!_reducedMotion) {
      try {
        await _exit.forward().orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
    }

    setState(() => _showSplash = false);
    if (!_reducedMotion) _home.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _exit.dispose();
    _home.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Keep the actual app mounted underneath the splash, so its first frame
        // is already drawn — and its data already fetched — when it is revealed.
        ExcludeSemantics(
          excluding: _showSplash,
          child: IgnorePointer(
            ignoring: _showSplash,
            child: AnimatedBuilder(
              animation: _home,
              child: widget.child,
              builder: (context, child) {
                final progress = Curves.easeOutQuart.transform(_home.value);
                final animateHome = !_showSplash && !_reducedMotion;

                return Opacity(
                  opacity: animateHome ? lerpDouble(0.7, 1, progress)! : 1,
                  child: Transform.translate(
                    offset: Offset(0, animateHome ? lerpDouble(8, 0, progress)! : 0),
                    child: child,
                  ),
                );
              },
            ),
          ),
        ),

        if (_showSplash)
          Positioned.fill(
            child: Semantics(
              label: 'Launching Birthday Reminder',
              liveRegion: true,
              child: AnimatedBuilder(
                animation: Listenable.merge([_entrance, _exit]),
                builder: (context, _) {
                  // The Figma timeline, remapped onto the two controllers.
                  final time =
                      _entrance.value * _entranceFraction + _exit.value * (1 - _entranceFraction);

                  // CSS equivalent: ease.
                  const fadeCurve = Cubic(0.25, 0.1, 0.25, 1);

                  // CSS equivalent: cubic-bezier(.22, 1, .36, 1).
                  const iconCurve = Cubic(0.22, 1, 0.36, 1);

                  final backgroundOpacity = _reducedMotion || time <= 0.72
                      ? 1.0
                      : 1 - fadeCurve.transform(((time - 0.72) / 0.28).clamp(0.0, 1.0));

                  double iconOpacity;
                  double iconScale;

                  if (_reducedMotion) {
                    iconOpacity = 1;
                    iconScale = 1;
                  } else if (time < 0.24) {
                    final progress = iconCurve.transform((time / 0.24).clamp(0.0, 1.0));
                    iconOpacity = progress;
                    iconScale = lerpDouble(0.78, 1, progress)!;
                  } else if (time <= 0.66) {
                    iconOpacity = 1;
                    iconScale = 1;
                  } else {
                    final progress = iconCurve.transform(((time - 0.66) / 0.34).clamp(0.0, 1.0));
                    iconOpacity = 1 - progress;
                    iconScale = lerpDouble(1, 1.16, progress)!;
                  }

                  return Opacity(
                    opacity: backgroundOpacity,
                    child: ColoredBox(
                      color: paletteOf(context).background,
                      child: Center(
                        child: ExcludeSemantics(
                          child: Opacity(
                            opacity: iconOpacity,
                            child: Transform.scale(
                              scale: iconScale,
                              child: const BirthdayAppIcon(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

/// The 112 × 112 mark: the same calendar page and cake as the launcher icon, in
/// the same fixed colours, so the native launch screen and this one agree.
class BirthdayAppIcon extends StatelessWidget {
  const BirthdayAppIcon({super.key});

  static const teal = Color(0xFF0A6870);
  static const pink = Color(0xFFFF9DBB);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(30)),
      alignment: Alignment.center,
      child: Container(
        width: 68,
        height: 68,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)),
        child: const Column(
          children: [
            ColoredBox(color: pink, child: SizedBox(width: 68, height: 17)),
            Expanded(child: Center(child: Icon(Icons.cake, size: 44, color: teal))),
          ],
        ),
      ),
    );
  }
}
