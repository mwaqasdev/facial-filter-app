import 'dart:math' as math;

import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/models/filter_stack_item.dart';
import 'package:facial_filter_app/models/filter_type.dart';
import 'package:image/image.dart' as img;

/// Shared DIP utilities: clamping, grayscale, masks, and convolution helpers.
class DipUtils {
  DipUtils._();

  static int clamp255(num value) => value.round().clamp(0, 255);

  static int luminance(img.Pixel pixel, FilterParams params) {
    return clamp255(
      pixel.r * params.grayR + pixel.g * params.grayG + pixel.b * params.grayB,
    );
  }

  static bool isInsideEllipse(
    int x,
    int y,
    int width,
    int height,
    FilterParams params,
  ) {
    final cx = params.maskCenterX * width;
    final cy = params.maskCenterY * height;
    final rx = params.maskRadiusX * width;
    final ry = params.maskRadiusY * height;
    if (rx <= 0 || ry <= 0) return false;
    final dx = (x - cx) / rx;
    final dy = (y - cy) / ry;
    return dx * dx + dy * dy <= 1;
  }

  static bool maskAllows(int x, int y, int w, int h, FilterParams params) {
    final inside = isInsideEllipse(x, y, w, h, params);
    return params.invertMask ? !inside : inside;
  }

  /// Odd kernel size enforced for symmetric convolution.
  static int oddKernel(int size) {
    final clamped = size.clamp(3, 31);
    return clamped.isOdd ? clamped : clamped + 1;
  }

  static img.Image copy(img.Image source) => img.Image.from(source);

  static List<img.Image> frameBuffer = [];

  static void pushFrame(img.Image frame, int maxFrames) {
    frameBuffer.add(img.Image.from(frame));
    while (frameBuffer.length > maxFrames) {
      frameBuffer.removeAt(0);
    }
  }

  static void clearFrames() => frameBuffer.clear();

  static img.Image averageFrames() {
    if (frameBuffer.isEmpty) {
      throw StateError('No frames in buffer');
    }
    if (frameBuffer.length == 1) return img.Image.from(frameBuffer.first);

    final w = frameBuffer.first.width;
    final h = frameBuffer.first.height;
    final out = img.Image(width: w, height: h);

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var rSum = 0.0, gSum = 0.0, bSum = 0.0;
        for (final frame in frameBuffer) {
          final p = frame.getPixel(x, y);
          rSum += p.r;
          gSum += p.g;
          bSum += p.b;
        }
        final n = frameBuffer.length;
        out.setPixelRgba(
          x,
          y,
          clamp255(rSum / n),
          clamp255(gSum / n),
          clamp255(bSum / n),
          255,
        );
      }
    }
    return out;
  }
}

/// Color dodge blend: base / (255 - blend) — classic sketch pipeline step.
int colorDodge(int base, int blend) {
  if (blend >= 255) return 255;
  return DipUtils.clamp255((base * 255) / (255 - blend));
}

abstract class DipFilter {
  FilterId get id;
  String get description;

  img.Image apply(img.Image input, FilterParams params);
}

class NegativeFilter implements DipFilter {
  @override
  FilterId get id => FilterId.negative;

  @override
  String get description =>
      'Point processing: s = 255 - r for each RGB channel.';

  @override
  img.Image apply(img.Image input, FilterParams params) {
    final out = DipUtils.copy(input);
    for (final pixel in out) {
      pixel
        ..r = 255 - pixel.r
        ..g = 255 - pixel.g
        ..b = 255 - pixel.b;
    }
    return out;
  }
}

class BrightnessFilter implements DipFilter {
  @override
  FilterId get id => FilterId.brightness;

  @override
  String get description =>
      'Linear transformation: s = r + β (brightness offset).';

  @override
  img.Image apply(img.Image input, FilterParams params) {
    final beta = params.brightness;
    final out = DipUtils.copy(input);
    for (final pixel in out) {
      pixel
        ..r = DipUtils.clamp255(pixel.r + beta)
        ..g = DipUtils.clamp255(pixel.g + beta)
        ..b = DipUtils.clamp255(pixel.b + beta);
    }
    return out;
  }
}

class GhostingFilter implements DipFilter {
  @override
  FilterId get id => FilterId.ghosting;

  @override
  String get description =>
      'Temporal averaging: average last N frames per pixel.';

  @override
  img.Image apply(img.Image input, FilterParams params) {
    DipUtils.pushFrame(input, params.ghostFrameCount);
    return DipUtils.averageFrames();
  }
}

class SketchFilter implements DipFilter {
  @override
  FilterId get id => FilterId.sketch;

  @override
  String get description =>
      'Grayscale → invert → Gaussian blur → color dodge blend.';

  @override
  img.Image apply(img.Image input, FilterParams params) {
    final gray = img.Image(width: input.width, height: input.height);
    for (var y = 0; y < input.height; y++) {
      for (var x = 0; x < input.width; x++) {
        final p = input.getPixel(x, y);
        final lum = DipUtils.luminance(p, params);
        gray.setPixelRgba(x, y, lum, lum, lum, 255);
      }
    }

    final inverted = img.Image.from(gray);
    for (final pixel in inverted) {
      final v = 255 - pixel.r;
      pixel
        ..r = v
        ..g = v
        ..b = v;
    }

    final blurred = img.gaussianBlur(inverted, radius: params.sketchBlur);

    final out = img.Image.from(input);
    for (var y = 0; y < input.height; y++) {
      for (var x = 0; x < input.width; x++) {
        final base = DipUtils.luminance(input.getPixel(x, y), params);
        final blend = blurred.getPixel(x, y).r.toInt();
        final v = colorDodge(base, blend);
        out.setPixelRgba(x, y, v, v, v, 255);
      }
    }
    return out;
  }
}

class BlurBackgroundFilter implements DipFilter {
  @override
  FilterId get id => FilterId.blurBackground;

  @override
  String get description =>
      'Kernel convolution on background; elliptical mask preserves subject.';

  @override
  img.Image apply(img.Image input, FilterParams params) {
    final blurred = img.gaussianBlur(input, radius: params.blurRadius);
    final out = DipUtils.copy(input);

    for (var y = 0; y < input.height; y++) {
      for (var x = 0; x < input.width; x++) {
        if (!DipUtils.isInsideEllipse(
          x,
          y,
          input.width,
          input.height,
          params,
        )) {
          final bp = blurred.getPixel(x, y);
          out.setPixelRgba(x, y, bp.r, bp.g, bp.b, bp.a.toInt());
        }
      }
    }
    return out;
  }
}

class NoiseReductionFilter implements DipFilter {
  @override
  FilterId get id => FilterId.noiseReduction;

  @override
  String get description =>
      'Box smoothing / low-pass spatial filter for denoising.';

  @override
  img.Image apply(img.Image input, FilterParams params) {
    final k = DipUtils.oddKernel(params.noiseStrength);
    return _boxBlur(input, k);
  }

  img.Image _boxBlur(img.Image input, int kernel) {
    final half = kernel ~/ 2;
    final out = img.Image(width: input.width, height: input.height);

    for (var y = 0; y < input.height; y++) {
      for (var x = 0; x < input.width; x++) {
        var rSum = 0, gSum = 0, bSum = 0, count = 0;
        for (var ky = -half; ky <= half; ky++) {
          for (var kx = -half; kx <= half; kx++) {
            final sx = (x + kx).clamp(0, input.width - 1);
            final sy = (y + ky).clamp(0, input.height - 1);
            final p = input.getPixel(sx, sy);
            rSum += p.r.toInt();
            gSum += p.g.toInt();
            bSum += p.b.toInt();
            count++;
          }
        }
        out.setPixelRgba(
          x,
          y,
          rSum ~/ count,
          gSum ~/ count,
          bSum ~/ count,
          255,
        );
      }
    }
    return out;
  }
}

class MaskingFilter implements DipFilter {
  @override
  FilterId get id => FilterId.masking;

  @override
  String get description =>
      'Apply negative transform only inside/outside elliptical mask region.';

  @override
  img.Image apply(img.Image input, FilterParams params) {
    final out = DipUtils.copy(input);
    for (var y = 0; y < input.height; y++) {
      for (var x = 0; x < input.width; x++) {
        if (DipUtils.maskAllows(x, y, input.width, input.height, params)) {
          final p = out.getPixel(x, y);
          out.setPixelRgba(
            x,
            y,
            255 - p.r.toInt(),
            255 - p.g.toInt(),
            255 - p.b.toInt(),
            p.a.toInt(),
          );
        }
      }
    }
    return out;
  }
}

class FilterRegistry {
  static final Map<FilterId, DipFilter> _filters = {
    FilterId.negative: NegativeFilter(),
    FilterId.brightness: BrightnessFilter(),
    FilterId.ghosting: GhostingFilter(),
    FilterId.sketch: SketchFilter(),
    FilterId.blurBackground: BlurBackgroundFilter(),
    FilterId.noiseReduction: NoiseReductionFilter(),
    FilterId.masking: MaskingFilter(),
  };

  static DipFilter get(FilterId id) => _filters[id]!;

  static List<DipFilter> get all => _filters.values.toList();
}

class ImageProcessor {
  img.Image applyStack(img.Image source, List<FilterStackItem> stack) {
    var current = DipUtils.copy(source);
    for (final item in stack) {
      if (!item.enabled) continue;
      if (item.id == FilterId.ghosting) continue;
      current = FilterRegistry.get(item.id).apply(current, item.params);
    }
    return current;
  }

  img.Image applySingle(img.Image source, FilterStackItem item) {
    return FilterRegistry.get(item.id).apply(source, item.params);
  }

  /// Downscale large images for responsive preview (performance awareness).
  img.Image normalizeForPreview(img.Image image, {int maxSide = 1280}) {
    final longest = math.max(image.width, image.height);
    if (longest <= maxSide) return image;
    final scale = maxSide / longest;
    return img.copyResize(
      image,
      width: (image.width * scale).round(),
      height: (image.height * scale).round(),
    );
  }
}
