import 'package:facial_filter_app/models/filter_params.dart';
import 'package:facial_filter_app/models/filter_type.dart';
import 'package:facial_filter_app/services/image_processor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('Negative filter inverts pixel values', () {
    final input = img.Image(width: 2, height: 1);
    input.setPixelRgba(0, 0, 100, 120, 140, 255);
    input.setPixelRgba(1, 0, 0, 0, 0, 255);

    final out = FilterRegistry.get(FilterId.negative).apply(input, const FilterParams());
    final p = out.getPixel(0, 0);

    expect(p.r, 155);
    expect(p.g, 135);
    expect(p.b, 115);
  });

  test('Brightness filter applies linear offset', () {
    final input = img.Image(width: 1, height: 1);
    input.setPixelRgba(0, 0, 100, 100, 100, 255);

    final out = FilterRegistry.get(FilterId.brightness).apply(
      input,
      const FilterParams(brightness: 30),
    );
    expect(out.getPixel(0, 0).r, 130);
  });
}
