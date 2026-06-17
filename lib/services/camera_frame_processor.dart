import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:facial_filter_app/services/camera_image_utils.dart';
import 'package:image/image.dart' as img;

/// Temporal frame averaging for ghosting / motion blur.
class GhostFrameProcessor {
  GhostFrameProcessor({
    this.maxFrames = 5,
    this.targetWidth = 480,
  });

  int maxFrames;
  final int targetWidth;
  int _targetHeight = 0;

  final List<img.Image> _buffer = [];

  int get bufferedCount => _buffer.length;
  bool get isReady => _buffer.length >= maxFrames;

  void reset() {
    _buffer.clear();
    _targetHeight = 0;
  }

  Uint8List? process(CameraImage input, CameraDescription camera) {
    var frame = CameraImageUtils.convert(input);
    if (frame == null) return null;

    frame = CameraImageUtils.orientForPortraitPreview(frame, camera);
    frame = CameraImageUtils.resize(frame, targetWidth);
    _targetHeight = frame.height;

    _buffer.add(frame);
    while (_buffer.length > maxFrames) {
      _buffer.removeAt(0);
    }

    return CameraImageUtils.toRgba(_average(_buffer));
  }

  img.Image _average(List<img.Image> frames) {
    if (frames.length == 1) return img.Image.from(frames.first);

    final w = frames.first.width;
    final h = frames.first.height;
    final out = img.Image(width: w, height: h);

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var rSum = 0.0, gSum = 0.0, bSum = 0.0;
        for (final frame in frames) {
          final p = frame.getPixel(x, y);
          rSum += p.r;
          gSum += p.g;
          bSum += p.b;
        }
        final n = frames.length;
        out.setPixelRgba(
          x,
          y,
          (rSum / n).round(),
          (gSum / n).round(),
          (bSum / n).round(),
          255,
        );
      }
    }
    return out;
  }

  int get displayWidth => _buffer.isEmpty ? targetWidth : _buffer.last.width;
  int get displayHeight =>
      _buffer.isEmpty ? _targetHeight : _buffer.last.height;
}
