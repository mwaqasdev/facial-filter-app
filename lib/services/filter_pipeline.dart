import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/models/filter_stack_item.dart';
import 'package:facial_filter_app/models/filter_type.dart';
import 'package:facial_filter_app/services/image_processor.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Applies the filter stack to a source image (used by editor and live camera).
class FilterPipeline {
  static img.Image applySync(
    img.Image source,
    List<FilterStackItem> stack,
    FilterParams devParams,
  ) {
    var current = img.Image.from(source);

    for (final item in stack) {
      if (!item.enabled) continue;
      if (item.id == FilterId.ghosting) continue;

      final merged = _mergeParams(item.params, devParams);
      current = FilterRegistry.get(item.id).apply(current, merged);
    }

    return current;
  }

  static Future<img.Image> applyAsync(
    img.Image source,
    List<FilterStackItem> stack,
    FilterParams devParams,
  ) {
    return compute(
      _processIsolate,
      _ProcessArgs(source, stack, devParams),
    );
  }

  static FilterParams _mergeParams(FilterParams item, FilterParams dev) {
    return FilterParams(
      brightness: item.brightness,
      kernelSize: dev.kernelSize,
      blurRadius: item.blurRadius,
      noiseStrength: item.noiseStrength,
      grayR: dev.grayR,
      grayG: dev.grayG,
      grayB: dev.grayB,
      sketchBlur: item.sketchBlur,
      maskCenterX: item.maskCenterX,
      maskCenterY: dev.maskCenterY,
      maskRadiusX: item.maskRadiusX,
      maskRadiusY: item.maskRadiusY,
      invertMask: item.invertMask,
      ghostFrameCount: item.ghostFrameCount,
    );
  }
}

class _ProcessArgs {
  _ProcessArgs(this.source, this.stack, this.devParams);
  final img.Image source;
  final List<FilterStackItem> stack;
  final FilterParams devParams;
}

img.Image _processIsolate(_ProcessArgs args) {
  return FilterPipeline.applySync(args.source, args.stack, args.devParams);
}
