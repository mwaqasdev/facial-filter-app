import 'package:flutter/material.dart';

/// Maps each filter to its Digital Image Processing concept for academic documentation.
enum DipConcept {
  pointProcessing('Point Processing'),
  linearTransformation('Linear Transformation'),
  temporalAveraging('Temporal / Frame Averaging'),
  spatialFiltering('Spatial Filtering'),
  kernelConvolution('Kernel Convolution'),
  smoothing('Smoothing / Denoising'),
  masking('Region Masking'),
  histogramAnalysis('Histogram Analysis');

  const DipConcept(this.label);
  final String label;
}

enum FilterId {
  negative('Negative / Invert', DipConcept.pointProcessing, Icons.invert_colors),
  brightness('Brightness', DipConcept.linearTransformation, Icons.brightness_6),
  ghosting('Ghosting / Motion', DipConcept.temporalAveraging, Icons.blur_on),
  sketch('Sketch', DipConcept.spatialFiltering, Icons.draw),
  blurBackground('Blur Background', DipConcept.kernelConvolution, Icons.portrait),
  noiseReduction('Noise Reduction', DipConcept.smoothing, Icons.grain),
  masking('Regional Mask', DipConcept.masking, Icons.crop_free);

  const FilterId(this.label, this.concept, this.icon);
  final String label;
  final DipConcept concept;
  final IconData icon;

  /// Filters available during live camera capture (ghosting has its own screen).
  static List<FilterId> get liveCamera => values.where((f) => f != FilterId.ghosting).toList();
}
