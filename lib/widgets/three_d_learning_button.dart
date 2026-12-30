import 'package:flutter/material.dart';

/// A child-friendly raised button with a soft 3D depth effect.
class ThreeDLearningButton extends StatefulWidget {
  const ThreeDLearningButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.enabled = true,
    this.loading = false,
    this.backgroundColor = const Color(0xFF635BDA),
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool enabled;
  final bool loading;
  final Color backgroundColor;
  final double height;

  @override
  State<ThreeDLearningButton> createState() => _ThreeDLearningButtonState();
}

class _ThreeDLearningButtonState extends State<ThreeDLearningButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && !widget.loading && widget.onPressed != null;
    final color = active ? widget.backgroundColor : Colors.grey.shade400;
    return GestureDetector(
      onTapDown: active ? (_) => setState(() => pressed = true) : null,
      onTapCancel: () => setState(() => pressed = false),
      onTapUp: active ? (_) => setState(() => pressed = false) : null,
      onTap: active ? widget.onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.translationValues(0, pressed ? 4 : 0, 0),
        height: widget.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, .18)!, color],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Color.lerp(color, Colors.white, .35)!, width: 1.2),
          boxShadow: pressed
              ? const []
              : [BoxShadow(
                  color: color.withValues(alpha: .34),
                  blurRadius: 0,
                  offset: const Offset(0, 5),
                )],
        ),
        child: Center(
          child: widget.loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: Colors.white, size: 22),
                      const SizedBox(width: 9),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .2,
                          shadows: [
                            Shadow(
                              color: Color(0x55000000),
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
