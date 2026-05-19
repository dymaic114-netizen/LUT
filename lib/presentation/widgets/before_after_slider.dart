import 'package:flutter/material.dart';

class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    super.key,
    required this.beforeWidget,
    required this.afterWidget,
    this.height = 240,
  });

  final Widget beforeWidget;
  final Widget afterWidget;
  final double height;

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _sliderPosition = 0.5;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final clipWidth = width * _sliderPosition;

          return Stack(
            children: [
              // After (full)
              SizedBox(
                width: width,
                height: widget.height,
                child: widget.afterWidget,
              ),
              // Before (clipped)
              Align(
                alignment: Alignment.centerLeft,
                child: ClipRect(
                  clipper: _LeftClipper(clipWidth),
                  child: SizedBox(
                    width: width,
                    height: widget.height,
                    child: widget.beforeWidget,
                  ),
                ),
              ),
              // Slider line
              Positioned(
                left: clipWidth - 1,
                top: 0,
                bottom: 0,
                child: Container(width: 2, color: Colors.white),
              ),
              // Slider handle
              Positioned(
                left: clipWidth - 16,
                top: (widget.height - 32) / 2,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      _sliderPosition =
                          ((_sliderPosition * width + details.delta.dx) / width)
                              .clamp(0.05, 0.95);
                    });
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.compare_arrows,
                        size: 18, color: Colors.black54),
                  ),
                ),
              ),
              // Labels
              Positioned(
                left: 8,
                top: 8,
                child: _LabelChip(label: '原始'),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: _LabelChip(label: 'LUT'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 11)),
    );
  }
}

class _LeftClipper extends CustomClipper<Rect> {
  _LeftClipper(this.width);
  final double width;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(covariant _LeftClipper oldClipper) =>
      oldClipper.width != width;
}
