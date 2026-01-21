import 'dart:io';

class ImageUtils {
  /// Retorna el tamaño del archivo en Megabytes (MB)
  static Future<double> getFileSizeInMB(File file) async {
    try {
      if (!await file.exists()) return 0;
      int sizeInBytes = await file.length();
      return sizeInBytes / (1024 * 1024);
    } catch (e) {
      return 0;
    }
  }
}
