import 'package:flutter/material.dart';

/// Before/After comparison slider.
///
/// Container width = parent width, height = width * imageHeight/imageWidth.
/// Both children fill the exact same rectangle via Positioned.fill.
/// beforeWidget (left) is clipped via ClipRect at percentage position.
/// afterWidget (right) fills full area underneath.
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
  double _position = 0.5; // 0.0 (far left) to 1.0 (far right)
  double? _dragStartGlobalX;
  double? _dragStartPosition;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final containerWidth = constraints.maxWidth;
        final containerHeight =
            containerWidth * widget.imageHeight / widget.imageWidth;

        return SizedBox(
          width: containerWidth,
          height: containerHeight,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) {
              _dragStartGlobalX = d.globalPosition.dx;
              _dragStartPosition = _position;
            },
            onHorizontalDragUpdate: (d) {
              final startGlobalX = _dragStartGlobalX;
              final startPos = _dragStartPosition;
              if (startGlobalX == null || startPos == null) return;
              final dx = d.globalPosition.dx - startGlobalX;
              setState(() {
                _position = (startPos + dx / containerWidth).clamp(0.02, 0.98);
              });
            },
            onHorizontalDragEnd: (_) {
              _dragStartGlobalX = null;
              _dragStartPosition = null;
            },
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // After — fills entire area (right side, LUT applied)
                Positioned.fill(child: widget.afterWidget),

                // Before — clipped from left (left side, original)
                Positioned.fill(
                  child: ClipRect(
                    clipper: _LeftClipper(clipWidth: containerWidth * _position),
                    child: widget.beforeWidget,
                  ),
                ),

                // Slider line
                Positioned(
                  left: containerWidth * _position - 1,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 2, color: Colors.white),
                ),

                // Handle
                Positioned(
                  left: containerWidth * _position - 18,
                  top: (containerHeight - 36) / 2,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.compare_arrows,
                        size: 20, color: Colors.black54),
                  ),
                ),

                // Labels
                if (_position > 0.15)
                  const Positioned(left: 8, top: 8, child: _Label('原始')),
                if (_position < 0.85)
                  const Positioned(right: 8, top: 8, child: _Label('LUT')),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text,
          style: const TextStyle(color: Colors.white, fontSize: 11)),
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
