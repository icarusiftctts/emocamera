import 'dart:isolate';
import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';

// The "Worker" that lives in the Isolate
class MLWorker {
  static void entryPoint(SendPort mainSendPort) async {
    final childReceivePort = ReceivePort();
    mainSendPort.send(childReceivePort.sendPort);

    // Load the interpreter inside the Isolate
    final interpreter = await Interpreter.fromAsset(
      'assets/models/emo_model.tflite',
    );

    await for (final message in childReceivePort) {
      final Uint8List yPlane = message['data'];
      final int width = message['width'];
      final int height = message['height'];
      final SendPort replyPort = message['replyPort'];

      // 1. Pre-process: Crop & Resize to 48x48
      // 2. Run Inference
      var input = _processYPlane(yPlane, width, height);
      var output = List.generate(1, (_) => List.filled(8, 0.0));

      interpreter.run(input, output);

      // 3. Find the highest probability emotion
      replyPort.send(output[0]);
    }
  }

  static List<dynamic> _processYPlane(Uint8List yPlane, int width, int height) {
    // Basic downsampling/cropping logic to get 48x48 from the Y-plane
    // For now, let's use a dummy fill to verify the pipeline
    return Float32List(1 * 48 * 48 * 1).reshape([1, 48, 48, 1]);
  }
}
