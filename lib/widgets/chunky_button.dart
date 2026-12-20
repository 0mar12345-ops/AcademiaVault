import 'package:flutter/material.dart';
import 'glass_card.dart';

/// A saturated, rounded button with a thick darker bottom edge that reads
/// as a physical ledge, Brilliant-app style. Pressing it drops the ledge
/// and nudges the button down 2px, then releases back. No new package:
/// just an [AnimatedContainer] trading margin for border width.
class ChunkyButton extends StatefulWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final VoidCallback? onPressed;

  const ChunkyButton({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.onPressed,
  });

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _pressed = false;

  Color get _ledgeColor {
    final hsl = HSLColor.fromColor(widget.color);
    return hsl
        .withLightness((hsl.lightness - 0.16).clamp(0.0, 1.0))
        .toColor();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;
    final fill = disabled ? widget.color.withAlpha(90) : widget.color;
    final ledge = disabled ? _ledgeColor.withAlpha(90) : _ledgeColor;

    return ClickableCursor(
      child: GestureDetector(
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: disabled ? null : () => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          margin: EdgeInsets.only(top: _pressed ? 2 : 0),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(14),
            border: Border(
              bottom: BorderSide(color: ledge, width: _pressed ? 0 : 4),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 16, color: Colors.white),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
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
