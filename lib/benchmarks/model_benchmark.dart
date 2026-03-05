import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';

class MLBenchmark {
  Interpreter? _interpreter;

  // Configuration for FER2013 Models
  final int inputSize = 48; // 48x48 pixels
  final int numChannels = 1; // Grayscale
  final int numEmotions =
      8; // Angry, Disgust, Fear, Happy, Sad, Surprise, Neutral

  Future<void> loadModel(String assetPath) async {
    try {
      // Initialize the interpreter from the asset
      _interpreter = await Interpreter.fromAsset(assetPath);
      print("✅ Model loaded successfully from $assetPath");

      // Print model shapes for verification
      print("Input shape: ${_interpreter!.getInputTensor(0).shape}");
      print("Output shape: ${_interpreter!.getOutputTensor(0).shape}");
    } catch (e) {
      print("❌ Failed to load model: $e");
    }
  }

  Future<void> runBenchmark() async {
    if (_interpreter == null) {
      print("⚠️ Load the model before running the benchmark.");
      return;
    }

    // 1. Prepare Dummy Input: [Batch, Height, Width, Channels]
    // We use a flat list and then 'reshape' it to the model's required dimensions
    var input = Float32List(
      1 * inputSize * inputSize * numChannels,
    ).reshape([1, inputSize, inputSize, numChannels]);

    // 2. Prepare Output Buffer: [Batch, Number of Emotions]
    var output = Float32List(1 * numEmotions).reshape([1, numEmotions]);

    print("🚀 Starting Benchmark (10 iterations)...");

    // 3. Warm-up Run (Crucial: The first run is always slow due to initialization)
    _interpreter!.run(input, output);

    // 4. Timing Loop
    int totalTime = 0;
    int iterations = 10;

    for (int i = 0; i < iterations; i++) {
      final stopwatch = Stopwatch()..start();

      _interpreter!.run(input, output);

      stopwatch.stop();
      totalTime += stopwatch.elapsedMilliseconds;
      print("   Run ${i + 1}: ${stopwatch.elapsedMilliseconds}ms");
    }

    double averageTime = totalTime / iterations;
    print("---------------------------------");
    print("📊 AVERAGE INFERENCE TIME: ${averageTime.toStringAsFixed(2)}ms");
    print("---------------------------------");
  }

  void dispose() {
    _interpreter?.close();
  }
}
