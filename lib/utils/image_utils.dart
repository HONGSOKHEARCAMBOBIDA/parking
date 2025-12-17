import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageUtils {
  static Future<Uint8List> compressImage(Uint8List bytes) async {
    final result = await FlutterImageCompress.compressWithList(
      bytes,
      minWidth: 80,    // very small width
      minHeight: 80,   // very small height
      quality: 20,     // aggressive compression
      format: CompressFormat.jpeg,
    );

    return Uint8List.fromList(result);
  }
}
