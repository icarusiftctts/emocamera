import 'dart:typed_data';

class ImageUtils {
  static Float32List processFaceCrop(
    Uint8List faceBytes,
    int faceWidth,
    int targetSize,
  ) {
    final Float32List input = Float32List(targetSize * targetSize);
    double scale = faceWidth / targetSize;

    for (int y = 0; y < targetSize; y++) {
      for (int x = 0; x < targetSize; x++) {
        int srcX = (x * scale).toInt();
        int srcY = (y * scale).toInt();
        int srcIndex = srcY * faceWidth + srcX;

        if (srcIndex < faceBytes.length) {
          input[y * targetSize + x] = faceBytes[srcIndex] / 255.0;
        }
      }
    }
    return input;
  }
}
