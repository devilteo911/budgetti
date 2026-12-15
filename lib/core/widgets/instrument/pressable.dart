import 'package:flutter/widgets.dart';

/// Tells its builder whether a finger is down and sinks what it draws to
/// [pressedScale] while it is held. Without [onPressed] it is off: no press, no tap.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onPressed,
    required this.pressedScale,
    required this.builder,
  });

  final VoidCallback? onPressed;
  final double pressedScale;
  final Widget Function(BuildContext context, bool pressed) builder;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: on ? (_) => _set(true) : null,
      onTapUp: on ? (_) => _set(false) : null,
      onTapCancel: on ? () => _set(false) : null,
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: on && _down ? widget.pressedScale : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.builder(context, on && _down),
      ),
    );
  }
}
