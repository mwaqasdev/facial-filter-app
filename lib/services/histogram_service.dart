import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/services/image_processor.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

/// Computes luminance histogram (256 bins) for real-time overlay visualization.
class HistogramService {
  List<int> computeLuminanceHistogram(img.Image image, FilterParams params) {
    final bins = List<int>.filled(256, 0);
    for (final pixel in image) {
      final lum = DipUtils.luminance(pixel, params);
      bins[lum]++;
    }
    return bins;
  }

  int get maxBin => _maxBin;
  int _maxBin = 1;

  void updateMax(List<int> bins) {
    _maxBin = bins.fold(1, (a, b) => a > b ? a : b);
  }

  Future<ui.Image> buildOverlayImage(
    img.Image source,
    FilterParams params, {
    double width = 160,
    double height = 80,
  }) async {
    final bins = computeLuminanceHistogram(source, params);
    updateMax(bins);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final bg = Paint()..color = const Color(0xAA000000);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, width, height),
        const Radius.circular(8),
      ),
      bg,
    );

    final barWidth = width / 256;
    final barPaint = Paint()..color = const Color(0xFF6C63FF);
    for (var i = 0; i < 256; i++) {
      final barH = (bins[i] / _maxBin) * (height - 8);
      canvas.drawRect(
        Rect.fromLTWH(i * barWidth, height - barH, barWidth + 0.5, barH),
        barPaint,
      );
    }

    final picture = recorder.endRecording();
    return picture.toImage(width.toInt(), height.toInt());
  }

  Uint8List binsToBytes(List<int> bins) {
    final normalized = Float32List(256);
    final max = bins.fold(1, (a, b) => a > b ? a : b);
    for (var i = 0; i < 256; i++) {
      normalized[i] = bins[i] / max;
    }
    return normalized.buffer.asUint8List();
  }
}
