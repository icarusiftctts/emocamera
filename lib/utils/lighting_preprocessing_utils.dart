import 'dart:typed_data';

class LightingEqualizer {
  static double computeBrightness(Uint8List pixels) {
    int sum = 0;

    for (int p in pixels) {
      sum += p;
    }

    return sum / pixels.length;
  }

  static Uint8List histogram(Uint8List pixels) {
    const bins = 256;
    List<int> hist = List.filled(bins, 0);

    for (int p in pixels) {
      hist[p]++;
    }

    List<int> cdf = List.filled(bins, 0);

    cdf[0] = hist[0];

    for (int i = 1; i < bins; i++) {
      cdf[i] = cdf[i - 1] + hist[i];
    }

    int cdfMin = cdf.firstWhere((v) => v > 0);

    int total = pixels.length;

    Uint8List output = Uint8List(total);

    for (int i = 0; i < total; i++) {
      int p = pixels[i];
      double newVal = (cdf[p] - cdfMin) / (total - cdfMin) * 255;
      output[i] = newVal.clamp(0, 255).toInt();
    }

    return output;
  }
}
