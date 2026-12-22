import 'dart:ui' show lerpDouble;

import 'package:budgetti/core/feel.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:flutter/material.dart';

/// The app opening: the coin of the logo goes into its slot, the slot thins into
/// the "oggi" line of the Home's month ruler, and the coin comes back up as the
/// amber key. It starts from the picture Android has just shown (the same mark,
/// same place, same colours: `flutter_native_splash.yaml`) and lies over the app,
/// which loads underneath and takes touches all along, so it never holds it up.
///
/// With no ruler on screen (no budget, the login) the slot fades out instead.
/// With animations off there is none of it.
class LaunchCoin extends StatefulWidget {
  const LaunchCoin({super.key, required this.child});

  final Widget child;

  /// 0..1, how far up the bar's amber key has come; 1 whenever nothing is opening.
  static final keyRise = ValueNotifier<double>(1);

  static const paintKey = Key('launch-coin');

  @override
  State<LaunchCoin> createState() => _LaunchCoinState();
}

class _LaunchCoinState extends State<LaunchCoin> with TickerProviderStateMixin {
  static const _ms = 1000;

  static Curve _span(int from, int to, Curve curve) =>
      Interval(from / _ms, to / _ms, curve: curve);

  // A short rest first, for the eye to have the mark
  static final _slide = _span(100, 380, Curves.easeIn);
  static final _thin = _span(420, 850, const Cubic(0.5, 0, 0.1, 1));
  static final _reveal = _span(580, 920, Curves.easeOut);
  static final _rise = _span(620, 1000, const Cubic(0.2, 0.9, 0.25, 1));
  static const _clac = 330 / _ms; // the coin's middle is past the edge
  static const _in = 420 / _ms; // the coin is in, the slot has not moved yet

  late final AnimationController _time;

  /// The Home may still be reading its budget when the coin is in: the slot
  /// waits for the ruler this long at most, then fades.
  late final AnimationController _wait;

  bool _started = false;
  bool _showing = false;
  bool _clacked = false;
  bool _looked = false;
  Rect? _needle;

  @override
  void initState() {
    super.initState();
    _time = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _ms),
    )..addListener(_tick);
    _wait = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..addListener(_look);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _showing = true;
    LaunchCoin.keyRise.value = 0;
    // After the first frame, the slow one: the clock starts with the next.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _time.animateTo(_in);
    });
  }

  void _tick() {
    final v = _time.value;
    if (!_clacked && v >= _clac) {
      _clacked = true;
      Feel.coin.play();
    }
    if (v == _in && !_looked) {
      _looked = true;
      _wait.forward();
    }
    LaunchCoin.keyRise.value = _rise.transform(v);
    if (v == 1) setState(() => _showing = false);
  }

  void _look() {
    _needle = _findNeedle();
    if (_needle == null && !_wait.isCompleted) return;
    _wait.stop();
    _time.forward();
  }

  /// Where the "oggi" line is, if it is on the screen in front.
  Rect? _findNeedle() {
    Element? found;
    void visit(Element e) {
      if (found != null) return;
      if (e.widget.key == TickRuler.markerKey) {
        found = e;
      } else {
        e.visitChildren(visit);
      }
    }

    context.visitChildElements(visit);
    if (found == null) return null;
    // Every route it is in must be the top one (a notification's tap may have
    // opened another screen over the Home).
    BuildContext? at = found;
    while (at != null) {
      final route = ModalRoute.of(at);
      if (route != null && !route.isCurrent) return null;
      at = route?.navigator?.context;
    }
    final box = found!.renderObject;
    final here = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero, ancestor: here) & box.size;
  }

  @override
  void dispose() {
    _time.dispose();
    _wait.dispose();
    LaunchCoin.keyRise.value = 1;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_showing)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _time,
              builder: (context, _) => CustomPaint(
                key: LaunchCoin.paintKey,
                painter: LaunchCoinPainter(
                  slide: _slide.transform(_time.value),
                  thin: _thin.transform(_time.value),
                  reveal: _reveal.transform(_time.value),
                  needle: _needle,
                  // Android's picture follows the system, not the app's setting
                  dark:
                      MediaQuery.platformBrightnessOf(context) ==
                      Brightness.dark,
                  ink: StrumentoTokens.of(context).ink,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One instant of the opening. The mark's numbers are units of Android's 108 x
/// 108 icon grid, drawn 288 dp wide as the system's splash is, and are the same
/// as in `tool/make_logo.py`: change one, change both.
@visibleForTesting
class LaunchCoinPainter extends CustomPainter {
  const LaunchCoinPainter({
    required this.slide,
    required this.thin,
    required this.reveal,
    required this.needle,
    required this.dark,
    required this.ink,
  });

  /// 0..1: the coin into the slot, the slot into the line, the app coming through.
  final double slide, thin, reveal;

  /// Where the slot goes; null = it fades where it is.
  final Rect? needle;
  final bool dark;
  final Color ink;

  static const _k = 288 / 108;
  static const _slot = Rect.fromLTRB(37.5, 27, 44.5, 81);
  static const _coin = Offset(57.5, 63);
  static const _r = 18.0;
  static const _travel = 34.0;

  /// The slot at this instant, on a screen of [size].
  // ponytail: the middle of Flutter's view is the middle of the window only edge
  // to edge (Android 15+, or a phone with no bar): before that the mark may sit
  // a few px off the system's picture.
  Rect slotRect(Size size) {
    final o = size.center(Offset.zero);
    Offset at(Offset p) => o + (p - const Offset(54, 54)) * _k;
    final start = Rect.fromPoints(at(_slot.topLeft), at(_slot.bottomRight));
    return Rect.lerp(start, needle ?? start, thin)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final body = dark ? StrumentoTokens.dark.body : StrumentoTokens.light.body;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = body.withValues(alpha: 1 - reveal),
    );
    if (slide < 1) _paintCoin(canvas, size);
    _paintSlot(canvas, slotRect(size));
  }

  void _paintCoin(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(_k);
    canvas.translate(-54, -54);
    // what is past the edge is in the slot
    final edge = _slot.right - 0.5;
    canvas.clipRect(Rect.fromLTRB(edge, 0, 200, 108));
    final c = _coin - Offset(_travel * slide, 0);
    final face = Rect.fromCircle(center: c, radius: _r);
    canvas.drawCircle(
      c + const Offset(0, 1.4),
      _r,
      Paint()
        ..color = const Color(0x473C2800)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.drawCircle(
      c,
      _r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6C045), Color(0xFFECAB24)],
        ).createShader(face),
    );
    final disc = Path()..addOval(face);
    void crescent(double dy, Color color) => canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        disc,
        Path()..addOval(face.translate(0, dy)),
      ),
      Paint()..color = color,
    );
    crescent(0.6, const Color(0x59FFFFFF));
    crescent(-0.6, const Color(0x47965F00));
    void ring(double dy, Color color) => canvas.drawCircle(
      c + Offset(0, dy),
      _r - 2.6 + 0.275,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.55
        ..color = color,
    );
    ring(0.6, const Color(0x47FFFFFF));
    ring(0, const Color(0x528C5800));
    final shade = Rect.fromLTWH(_slot.right, 0, 4.5, 108);
    canvas.drawPath(
      disc,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x6B5A3200), Color(0x005A3200)],
        ).createShader(shade),
    );
    canvas.restore();
  }

  void _paintSlot(Canvas canvas, Rect rect) {
    final depth = 1 - thin; // a hole at first, a plain line at last
    final alpha = needle == null ? 1 - thin : 1.0;
    if (alpha == 0) return;
    // a pill at first, the ruler's square line at last
    final radius = Radius.circular(lerpDouble(rect.width / 2, 0, thin)!);
    final hole = RRect.fromRectAndRadius(rect, radius);
    if (!dark) {
      canvas.drawRRect(
        hole.shift(const Offset(0, 0.8 * _k)),
        Paint()..color = Colors.white.withValues(alpha: 0.95 * depth),
      );
    }
    final top = dark ? const Color(0xFFD4D4D0) : const Color(0xFF0A0A0B);
    final foot = dark ? const Color(0xFFF8F8F5) : const Color(0xFF242427);
    Color to(Color c) => Color.lerp(c, ink, thin)!.withValues(alpha: alpha);
    canvas.drawRRect(
      hole,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [to(top), to(foot)],
        ).createShader(rect),
    );
    canvas.save();
    canvas.clipRRect(hole);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRRect(hole),
        Path()..addRRect(hole.shift(const Offset(0, 1.5 * _k))),
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: (dark ? 0.35 : 0.9) * depth)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8 * _k),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(LaunchCoinPainter old) =>
      slide != old.slide ||
      thin != old.thin ||
      reveal != old.reveal ||
      needle != old.needle ||
      dark != old.dark ||
      ink != old.ink;
}
