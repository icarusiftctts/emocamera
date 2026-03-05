import 'package:tflite_flutter/tflite_flutter.dart';

class MLBenchmark {
  Interpreter? interpreter;

  Future<void> loadModel(String path) async {
    interpreter = await Interpreter.fromAsset(path);
  }

  Future<void> runBenchmark() async {
    if (interpreter == null) return;
    // Mock 48x48 grayscale input
    var input = List.filled(1 * 48 * 48 * 1, 0.5).reshape([1, 48, 48, 1]);
    var output = List.filled(1 * 8, 0.0).reshape([1, 8]);

    final stopwatch = Stopwatch()..start();
    interpreter!.run(input, output);
    stopwatch.stop();
    print("⚡ Benchmark Inference: ${stopwatch.elapsedMilliseconds}ms");
  }

  void dispose() => interpreter?.close();
}
