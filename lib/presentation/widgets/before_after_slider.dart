import 'package:flutter/material.dart';

/// Before/After comparison slider — Xiaomi SU7 precision aesthetic.
///
/// Thin vertical line + small pill handle. No labels cluttering the image.
/// Percentage-based drag tracking for smooth, precise movement.
class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    super.key,
    required this.beforeWidget,
    required this.afterWidget,
    required this.imageWidth,
    required this.imageHeight,
  });

  final Widget beforeWidget;
  final Widget afterWidget;
  final int imageWidth;
  final int imageHeight;

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _position = 0.5;
  double? _dragStartGlobalX;
  double? _dragStartPosition;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = w * widget.imageHeight / widget.imageWidth;

        return SizedBox(
          width: w,
          height: h,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) {
              _dragStartGlobalX = d.globalPosition.dx;
              _dragStartPosition = _position;
            },
            onHorizontalDragUpdate: (d) {
              final startX = _dragStartGlobalX;
              final startPos = _dragStartPosition;
              if (startX == null || startPos == null) return;
              final dx = d.globalPosition.dx - startX;
              setState(() {
                _position = (startPos + dx / w).clamp(0.02, 0.98);
              });
            },
            onHorizontalDragEnd: (_) {
              _dragStartGlobalX = null;
              _dragStartPosition = null;
            },
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // After — full (LUT applied)
                Positioned.fill(child: widget.afterWidget),

                // Before — clipped from left (original)
                Positioned.fill(
                  child: ClipRect(
                    clipper: _LeftClipper(clipWidth: w * _position),
                    child: widget.beforeWidget,
                  ),
                ),

                // Slider line — ultra thin
                Positioned(
                  left: w * _position - 0.5,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 1, color: const Color(0xCCFAFAF5)),
                ),

                // Handle — small precise pill
                Positioned(
                  left: w * _position - 16,
                  top: (h - 32) / 2,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xE6FAFAF5),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 8,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.compare_arrows_rounded,
                      size: 16,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Clips from left edge to clipWidth.
class _LeftClipper extends CustomClipper<Rect> {
  _LeftClipper({required this.clipWidth});
  final double clipWidth;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, clipWidth, size.height);

  @override
  bool shouldReclip(covariant _LeftClipper old) => old.clipWidth != clipWidth;
}
