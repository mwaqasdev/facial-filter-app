import 'dart:typed_data';

import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/models/filter_type.dart';
import 'package:facial_filter_app/services/image_processor.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Primitive-only payload so [compute] can always serialize it.
class LiveProcessRequest {
  LiveProcessRequest({
    required this.jpegBytes,
    required this.filterId,
    this.brightness = 0,
    this.kernelSize = 5,
    this.blurRadius = 12,
    this.noiseStrength = 3,
    this.sketchBlur = 8,
    this.maskCenterX = 0.5,
    this.maskCenterY = 0.45,
    this.maskRadiusX = 0.35,
    this.maskRadiusY = 0.45,
    this.invertMask = false,
  });

  final Uint8List jpegBytes;
  final String filterId;
  final int brightness;
  final int kernelSize;
  final int blurRadius;
  final int noiseStrength;
  final int sketchBlur;
  final double maskCenterX;
  final double maskCenterY;
  final double maskRadiusX;
  final double maskRadiusY;
  final bool invertMask;

  FilterParams toParams() => FilterParams(
        brightness: brightness,
        kernelSize: kernelSize,
        blurRadius: blurRadius,
        noiseStrength: noiseStrength,
        sketchBlur: sketchBlur,
        maskCenterX: maskCenterX,
        maskCenterY: maskCenterY,
        maskRadiusX: maskRadiusX,
        maskRadiusY: maskRadiusY,
        invertMask: invertMask,
      );

  factory LiveProcessRequest.fromParams(
    Uint8List jpegBytes,
    FilterId filterId,
    FilterParams params,
  ) {
    return LiveProcessRequest(
      jpegBytes: jpegBytes,
      filterId: filterId.name,
      brightness: params.brightness,
      kernelSize: params.kernelSize,
      blurRadius: params.blurRadius,
      noiseStrength: params.noiseStrength,
      sketchBlur: params.sketchBlur,
      maskCenterX: params.maskCenterX,
      maskCenterY: params.maskCenterY,
      maskRadiusX: params.maskRadiusX,
      maskRadiusY: params.maskRadiusY,
      invertMask: params.invertMask,
    );
  }
}

/// Top-level for background isolate.
Uint8List? liveProcessIsolate(LiveProcessRequest request) {
  final decoded = img.decodeJpg(request.jpegBytes);
  if (decoded == null) return null;

  final filterId = FilterId.values.firstWhere((f) => f.name == request.filterId);
  final filtered = FilterRegistry.get(filterId).apply(decoded, request.toParams());
  return Uint8List.fromList(img.encodeJpg(filtered, quality: 85));
}

const liveFastFilters = {
  FilterId.negative,
  FilterId.brightness,
  FilterId.noiseReduction,
  FilterId.masking,
};

bool isLiveFastFilter(FilterId id) => liveFastFilters.contains(id);

class LiveCameraProcessor {
  LiveCameraProcessor._();

  /// Apply filter directly on an in-memory frame (no JPEG round-trip).
  static img.Image applyFilterSync(
    img.Image frame,
    FilterId filterId,
    FilterParams params,
  ) {
    return FilterRegistry.get(filterId).apply(frame, params);
  }

  static Future<img.Image?> applyFilterAsync(
    img.Image frame,
    FilterId filterId,
    FilterParams params,
  ) async {
    if (isLiveFastFilter(filterId)) {
      return applyFilterSync(frame, filterId, params);
    }

    final jpeg = Uint8List.fromList(img.encodeJpg(frame, quality: 75));
    final request = LiveProcessRequest.fromParams(jpeg, filterId, params);

    try {
      final out = await compute(liveProcessIsolate, request);
      return out == null ? null : img.decodeJpg(out);
    } catch (e) {
      debugPrint('Isolate filter failed, running on main thread: $e');
      final out = liveProcessIsolate(request);
      return out == null ? null : img.decodeJpg(out);
    }
  }
}
