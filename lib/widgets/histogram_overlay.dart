import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/services/histogram_service.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class HistogramOverlay extends StatefulWidget {
  const HistogramOverlay({
    super.key,
    required this.image,
    required this.params,
    required this.visible,
  });

  final img.Image? image;
  final FilterParams params;
  final bool visible;

  @override
  State<HistogramOverlay> createState() => _HistogramOverlayState();
}

class _HistogramOverlayState extends State<HistogramOverlay> {
  final _service = HistogramService();
  List<int> _bins = List.filled(256, 0);

  @override
  void didUpdateWidget(covariant HistogramOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && widget.image != null) {
      _bins = _service.computeLuminanceHistogram(widget.image!, widget.params);
      _service.updateMax(_bins);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible || widget.image == null) return const SizedBox.shrink();

    final maxBin = _bins.fold(1, (a, b) => a > b ? a : b);

    return Positioned(
      top: 12,
      right: 12,
      child: Container(
        width: 160,
        height: 90,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Luminance Histogram',
              style: TextStyle(fontSize: 9, color: Colors.white70),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: CustomPaint(
                painter: _HistogramPainter(bins: _bins, maxBin: maxBin),
                size: Size.infinite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistogramPainter extends CustomPainter {
  _HistogramPainter({required this.bins, required this.maxBin});

  final List<int> bins;
  final int maxBin;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF6C63FF);
    final barW = size.width / 256;
    for (var i = 0; i < 256; i++) {
      final h = (bins[i] / maxBin) * size.height;
      canvas.drawRect(
        Rect.fromLTWH(i * barW, size.height - h, barW + 0.5, h),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HistogramPainter oldDelegate) {
    return oldDelegate.bins != bins || oldDelegate.maxBin != maxBin;
  }
}

class DeveloperModePanel extends StatelessWidget {
  const DeveloperModePanel({
    super.key,
    required this.params,
    required this.onChanged,
  });

  final FilterParams params;
  final ValueChanged<FilterParams> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.code, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Developer Mode',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _devSlider(
              context,
              'Grayscale R weight',
              params.grayR,
              0,
              1,
              (v) => onChanged(params.copyWith(grayR: v)),
            ),
            _devSlider(
              context,
              'Grayscale G weight',
              params.grayG,
              0,
              1,
              (v) => onChanged(params.copyWith(grayG: v)),
            ),
            _devSlider(
              context,
              'Grayscale B weight',
              params.grayB,
              0,
              1,
              (v) => onChanged(params.copyWith(grayB: v)),
            ),
            _devSlider(
              context,
              'Default kernel size',
              params.kernelSize.toDouble(),
              3,
              21,
              (v) => onChanged(params.copyWith(kernelSize: v.round())),
            ),
            _devSlider(
              context,
              'Mask center Y',
              params.maskCenterY,
              0.2,
              0.8,
              (v) => onChanged(params.copyWith(maskCenterY: v)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _devSlider(
    BuildContext context,
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class FpsCounter extends StatelessWidget {
  const FpsCounter({super.key, required this.fps});

  final double fps;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '${fps.toStringAsFixed(0)} FPS',
        style: const TextStyle(fontSize: 11, color: Colors.white70),
      ),
    );
  }
}
