import 'package:camera/camera.dart';
import 'package:emocamera/benchmarks/model_benchmark.dart';
import 'package:flutter/material.dart';

class CameraStreamTest extends StatefulWidget {
  @override
  _CameraStreamTestState createState() => _CameraStreamTestState();
}

class _CameraStreamTestState extends State<CameraStreamTest> {
  CameraController? controller;
  List<CameraDescription>? cameras;
  int frameCount = 0;
  double fps = 0;
  DateTime? lastFrameTime;
  String frameResolution = "";

  @override
  void initState() {
    super.initState();
    setupCamera();
  }

  Future<void> setupCamera() async {
    cameras = await availableCameras();
    // Use the front camera for FER (Facial Emotion Recognition)
    final frontCamera = cameras!.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );

    controller = CameraController(
      frontCamera,
      ResolutionPreset.medium, // Start medium to balance load
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420, // Standard for Android/iOS
    );

    await controller!.initialize();

    // Start the stream
    controller!.startImageStream((CameraImage image) {
      _calculateFPS(image);
    });

    if (mounted) setState(() {});
  }

  void _calculateFPS(CameraImage image) {
    frameCount++;
    final now = DateTime.now();

    if (lastFrameTime != null) {
      final difference = now.difference(lastFrameTime!).inMilliseconds;
      if (difference > 0) {
        setState(() {
          fps = 1000 / difference;
          frameResolution = "${image.width}x${image.height}";
        });
      }
    }
    lastFrameTime = now;

    // Console log every 30 frames to avoid flooding
    if (frameCount % 30 == 0) {
      print(
        "Frame: $frameCount | FPS: ${fps.toStringAsFixed(1)} | Res: $frameResolution",
      );
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Experiment 1: Raw Stream")),
      body: Stack(
        children: [
          CameraPreview(controller!),
          Positioned(
            top: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.all(8),
              color: Colors.black54,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "FPS: ${fps.toStringAsFixed(1)}",
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    "Res: $frameResolution",
                    style: const TextStyle(color: Colors.white),
                  ),

                  ElevatedButton(
                    onPressed: () async {
                      MLBenchmark benchmark = MLBenchmark();

                      // 1. Load (Ensure the filename matches your pubspec exactly)
                      await benchmark.loadModel(
                        'assets/models/emo_model.tflite',
                      );

                      // 2. Execute
                      await benchmark.runBenchmark();

                      // 3. Cleanup
                      benchmark.dispose();
                    },
                    child: const Text("Run ML Test"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
