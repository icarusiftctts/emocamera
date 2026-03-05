import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../utils/image_utils.dart';

class MLService {
  IsolateInterpreter? _isolateInterpreter;
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(performanceMode: FaceDetectorMode.accurate),
  );

  Future<void> initialize() async {
    final interpreter = await Interpreter.fromAsset(
      'assets/models/emo_model.tflite',
    );
    _isolateInterpreter = await IsolateInterpreter.create(
      address: interpreter.address,
    );
    print("✅ MLService: Background Isolate and FaceDetector ready");
  }

  Future<List<double>> predict(CameraImage image, int width, int height) async {
    if (_isolateInterpreter == null) return [];

    try {
      final inputImage = _prepareInputImage(image);
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) return [];

      final face = faces.first;
      // We use Plane 0 (Y-Plane) for the crop as it contains the grayscale data
      final Uint8List faceCrop = _cropFaceFromYPlane(
        image.planes[0].bytes,
        width,
        height,
        face.boundingBox,
      );

      var input = ImageUtils.processFaceCrop(
        faceCrop,
        face.boundingBox.width.toInt(),
        48,
      );
      var output = List.filled(1 * 8, 0.0).reshape([1, 8]);

      await _isolateInterpreter!.run(input.reshape([1, 48, 48, 1]), output);

      return _applySoftmax(List<double>.from(output[0]));
    } catch (e) {
      print("❌ Prediction Error: $e");
      return [];
    }
  }

  /// The most robust way to prepare InputImage for Android
  InputImage _prepareInputImage(CameraImage image) {
    return InputImage.fromBytes(
      bytes: image.planes.first.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotation.rotation0deg,
        format: InputImageFormat.nv21,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Uint8List _cropFaceFromYPlane(
    Uint8List yBytes,
    int imgWidth,
    int imgHeight,
    Rect rect,
  ) {
    int left = rect.left.toInt().clamp(0, imgWidth);
    int top = rect.top.toInt().clamp(0, yBytes.length ~/ imgWidth);
    int width = rect.width.toInt();
    int height = rect.height.toInt();
    width = math.min(width, imgWidth - left);
    height = math.min(height, imgHeight - top);

    Uint8List faceCrop = Uint8List(width * height);
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        int srcIndex = (top + y) * imgWidth + (left + x);
        if (left + x >= imgWidth || top + y >= imgHeight) continue;
        if (srcIndex < yBytes.length)
          faceCrop[y * width + x] = yBytes[srcIndex];
      }
    }
    return faceCrop;
  }

  List<double> _applySoftmax(List<double> logits) {
    final maxLogit = logits.reduce(math.max);
    final scores = logits.map((l) => math.exp(l - maxLogit)).toList();
    final sum = scores.reduce((a, b) => a + b);
    return scores.map((s) => s / sum).toList();
  }

  void dispose() {
    _faceDetector.close();
    _isolateInterpreter?.close();
  }
}
