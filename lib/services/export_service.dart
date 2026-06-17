import 'dart:io';
import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  static const _album = 'Facial Filter App';

  Future<bool> _ensureGalleryAccess() async {
    if (await Gal.hasAccess(toAlbum: true)) return true;
    return Gal.requestAccess(toAlbum: true);
  }

  /// Saves a PNG to the device photo gallery.
  Future<String> savePng(img.Image image, {String prefix = 'filtered'}) async {
    final allowed = await _ensureGalleryAccess();
    if (!allowed) {
      throw StateError('Gallery permission denied');
    }

    final name = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.png';
    final bytes = Uint8List.fromList(img.encodePng(image));
    await Gal.putImageBytes(bytes, name: name, album: _album);
    return name;
  }

  Future<void> sharePng(img.Image image) async {
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/share_${DateTime.now().millisecondsSinceEpoch}.png';
    await File(path).writeAsBytes(Uint8List.fromList(img.encodePng(image)));
    await Share.shareXFiles([XFile(path)], text: 'Facial Filter App — DIP Project');
  }
}
