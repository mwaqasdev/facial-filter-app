/// Tunable parameters shared across filters and developer mode.
class FilterParams {
  const FilterParams({
    this.brightness = 0,
    this.kernelSize = 5,
    this.blurRadius = 12,
    this.noiseStrength = 3,
    this.grayR = 0.299,
    this.grayG = 0.587,
    this.grayB = 0.114,
    this.sketchBlur = 8,
    this.maskCenterX = 0.5,
    this.maskCenterY = 0.45,
    this.maskRadiusX = 0.35,
    this.maskRadiusY = 0.45,
    this.invertMask = false,
    this.ghostFrameCount = 5,
  });

  final int brightness;
  final int kernelSize;
  final int blurRadius;
  final int noiseStrength;
  final double grayR;
  final double grayG;
  final double grayB;
  final int sketchBlur;
  final double maskCenterX;
  final double maskCenterY;
  final double maskRadiusX;
  final double maskRadiusY;
  final bool invertMask;
  final int ghostFrameCount;

  FilterParams copyWith({
    int? brightness,
    int? kernelSize,
    int? blurRadius,
    int? noiseStrength,
    double? grayR,
    double? grayG,
    double? grayB,
    int? sketchBlur,
    double? maskCenterX,
    double? maskCenterY,
    double? maskRadiusX,
    double? maskRadiusY,
    bool? invertMask,
    int? ghostFrameCount,
  }) {
    return FilterParams(
      brightness: brightness ?? this.brightness,
      kernelSize: kernelSize ?? this.kernelSize,
      blurRadius: blurRadius ?? this.blurRadius,
      noiseStrength: noiseStrength ?? this.noiseStrength,
      grayR: grayR ?? this.grayR,
      grayG: grayG ?? this.grayG,
      grayB: grayB ?? this.grayB,
      sketchBlur: sketchBlur ?? this.sketchBlur,
      maskCenterX: maskCenterX ?? this.maskCenterX,
      maskCenterY: maskCenterY ?? this.maskCenterY,
      maskRadiusX: maskRadiusX ?? this.maskRadiusX,
      maskRadiusY: maskRadiusY ?? this.maskRadiusY,
      invertMask: invertMask ?? this.invertMask,
      ghostFrameCount: ghostFrameCount ?? this.ghostFrameCount,
    );
  }
}
