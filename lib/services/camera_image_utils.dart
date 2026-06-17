import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

/// Shared camera helpers for live preview and capture processing.
class CameraImageUtils {
  CameraImageUtils._();

  /// Portrait display aspect (width ÷ height) for a [CameraController].
  static double portraitAspectRatio(CameraController controller) {
    final previewSize = controller.value.previewSize;
    if (previewSize == null) return 9 / 16;

    if (previewSize.width > previewSize.height) {
      return previewSize.height / previewSize.width;
    }
    return previewSize.width / previewSize.height;
  }

  /// SizedBox dimensions that match how [CameraPreview] lays out in portrait.
  static (double width, double height) portraitPreviewSize(
    CameraController controller,
  ) {
    final previewSize = controller.value.previewSize;
    if (previewSize == null) return (9, 16);

    if (previewSize.width > previewSize.height) {
      return (previewSize.height.toDouble(), previewSize.width.toDouble());
    }
    return (previewSize.width.toDouble(), previewSize.height.toDouble());
  }

  /// JPEG from [takePicture] is already rotated — only mirror front camera.
  static img.Image orientJpegCapture(
    img.Image source,
    CameraDescription camera,
  ) {
    if (camera.lensDirection == CameraLensDirection.front) {
      return img.copyFlip(source, direction: img.FlipDirection.horizontal);
    }
    return img.Image.from(source);
  }

  static img.Image resize(img.Image source, int maxWidth) {
    if (source.width <= maxWidth) return img.Image.from(source);
    final h = (source.height * maxWidth / source.width).round();
    return img.copyResize(source, width: maxWidth, height: h);
  }

  static img.Image cropCover(img.Image source, double targetAspect) {
    final srcAspect = source.width / source.height;
    if ((srcAspect - targetAspect).abs() < 0.02) return img.Image.from(source);

    if (srcAspect > targetAspect) {
      final newW = (source.height * targetAspect).round();
      final x0 = ((source.width - newW) / 2).round();
      return img.copyCrop(
        source,
        x: x0,
        y: 0,
        width: newW,
        height: source.height,
      );
    }

    final newH = (source.width / targetAspect).round();
    final y0 = ((source.height - newH) / 2).round();
    return img.copyCrop(
      source,
      x: 0,
      y: y0,
      width: source.width,
      height: newH,
    );
  }

  static Uint8List toRgba(img.Image image) {
    final rgba = img.Image(
      width: image.width,
      height: image.height,
      numChannels: 4,
    );
    for (final pixel in image) {
      rgba.setPixelRgba(
        pixel.x,
        pixel.y,
        pixel.r.toInt(),
        pixel.g.toInt(),
        pixel.b.toInt(),
        255,
      );
    }
    return rgba.getBytes(order: img.ChannelOrder.rgba);
  }

  /// YUV stream → RGB (ghosting mode only).
  static img.Image? convert(CameraImage image) {
    if (image.planes.isEmpty) return null;

    final width = image.width;
    final height = image.height;
    if (width <= 0 || height <= 0) return null;

    final yPlane = image.planes[0];
    final out = img.Image(width: width, height: height);

    if (image.planes.length == 2) {
      _fillFromNv21(out, yPlane, image.planes[1], width, height);
      return out;
    }

    if (image.planes.length >= 3) {
      _fillFromYuv420(
        out,
        yPlane,
        image.planes[1],
        image.planes[2],
        width,
        height,
      );
      return out;
    }

    return null;
  }

  static void _fillFromNv21(
    img.Image out,
    Plane yPlane,
    Plane vuPlane,
    int width,
    int height,
  ) {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final yIndex = y * yPlane.bytesPerRow + x;
        final uvIndex = (y ~/ 2) * vuPlane.bytesPerRow + (x ~/ 2) * 2;

        if (yIndex >= yPlane.bytes.length || uvIndex + 1 >= vuPlane.bytes.length) {
          continue;
        }

        final yp = yPlane.bytes[yIndex];
        final vp = vuPlane.bytes[uvIndex];
        final up = vuPlane.bytes[uvIndex + 1];
        final rgb = _yuvToRgb(yp, up, vp);
        out.setPixelRgb(x, y, rgb.$1, rgb.$2, rgb.$3);
      }
    }
  }

  static void _fillFromYuv420(
    img.Image out,
    Plane yPlane,
    Plane uPlane,
    Plane vPlane,
    int width,
    int height,
  ) {
    final uvPixelStride = uPlane.bytesPerPixel ?? 1;

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final yIndex = y * yPlane.bytesPerRow + x;
        final uvIndex =
            (y ~/ 2) * uPlane.bytesPerRow + (x ~/ 2) * uvPixelStride;

        if (yIndex >= yPlane.bytes.length) continue;

        final yp = yPlane.bytes[yIndex];
        int up;
        int vp;

        if (uvPixelStride == 2) {
          if (uvIndex + 1 >= uPlane.bytes.length) continue;
          up = uPlane.bytes[uvIndex];
          vp = uPlane.bytes[uvIndex + 1];
        } else {
          if (uvIndex >= uPlane.bytes.length) continue;
          up = uPlane.bytes[uvIndex];
          vp = vPlane.bytes[uvIndex.clamp(0, vPlane.bytes.length - 1)];
        }

        final rgb = _yuvToRgb(yp, up, vp);
        out.setPixelRgb(x, y, rgb.$1, rgb.$2, rgb.$3);
      }
    }
  }

  static (int, int, int) _yuvToRgb(int y, int u, int v) {
    final r = (y + 1.402 * (v - 128)).round().clamp(0, 255);
    final g =
        (y - 0.344136 * (u - 128) - 0.714136 * (v - 128)).round().clamp(0, 255);
    final b = (y + 1.772 * (u - 128)).round().clamp(0, 255);
    return (r, g, b);
  }

  /// Rotate / mirror a YUV stream frame to match [CameraPreview] in portrait.
  static img.Image orientForPortraitPreview(
    img.Image source,
    CameraDescription camera,
  ) {
    var result = img.Image.from(source);

    final rotation = camera.sensorOrientation;
    if (rotation != 0) {
      result = img.copyRotate(result, angle: rotation);
    }

    if (camera.lensDirection == CameraLensDirection.front) {
      result = img.copyFlip(result, direction: img.FlipDirection.horizontal);
    }

    return result;
  }
}

/// Full-screen camera — preserves native aspect ratio (no stretch).
class CameraPreviewLayer extends StatelessWidget {
  const CameraPreviewLayer({
    super.key,
    required this.controller,
    this.filteredFrame,
    this.filterActive = false,
  });

  final CameraController controller;
  final ui.Image? filteredFrame;
  final bool filterActive;

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const ColoredBox(color: Colors.black);
    }

    final (childW, childH) = CameraImageUtils.portraitPreviewSize(controller);
    final showFiltered = filterActive && filteredFrame != null;

    return ColoredBox(
      color: Colors.black,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.center,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: childW,
              height: childH,
              child: showFiltered
                  ? RawImage(
                      image: filteredFrame,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                    )
                  : CameraPreview(controller),
            ),
          ),
        ),
      ),
    );
  }
}
