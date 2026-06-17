import 'dart:typed_data';

import 'package:flutter/material.dart';

class BeforeAfterView extends StatelessWidget {
  const BeforeAfterView({
    super.key,
    required this.beforeBytes,
    required this.afterBytes,
    required this.showComparison,
    required this.splitRatio,
    required this.onSplitChanged,
  });

  final Uint8List? beforeBytes;
  final Uint8List? afterBytes;
  final bool showComparison;
  final double splitRatio;
  final ValueChanged<double> onSplitChanged;

  @override
  Widget build(BuildContext context) {
    if (beforeBytes == null) {
      return const Center(child: Text('No image loaded'));
    }

    if (!showComparison || afterBytes == null) {
      return Image.memory(afterBytes ?? beforeBytes!, fit: BoxFit.contain);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final splitX = w * splitRatio;

        return Stack(
          fit: StackFit.expand,
          children: [
            Image.memory(afterBytes!, fit: BoxFit.contain),
            ClipRect(
              clipper: _LeftClipper(splitX),
              child: Image.memory(beforeBytes!, fit: BoxFit.contain),
            ),
            Positioned(
              left: splitX - 1,
              top: 0,
              bottom: 0,
              child: Container(width: 2, color: Colors.white),
            ),
            Positioned(
              left: splitX - 16,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onHorizontalDragUpdate: (d) {
                  final local = (splitX + d.delta.dx) / w;
                  onSplitChanged(local.clamp(0.05, 0.95));
                },
                child: Container(
                  width: 32,
                  color: Colors.transparent,
                  alignment: Alignment.center,
                  child: Container(
                    width: 28,
                    height: 28,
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
                    child: const Icon(Icons.compare, size: 16, color: Colors.black87),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: _label('Before'),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: _label('After'),
            ),
          ],
        );
      },
    );
  }

  Widget _label(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: const TextStyle(fontSize: 11)),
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
