import 'package:camera/camera.dart';
import 'package:emocamera/ui/face_overlay.dart';
import 'package:flutter/material.dart';

import '../services/emotional_score.dart';
import '../services/ml_service.dart';

class CameraStreamTest extends StatefulWidget {
  @override
  _CameraStreamTestState createState() => _CameraStreamTestState();
}

class _CameraStreamTestState extends State<CameraStreamTest> {
  CameraController? controller;
  final MLService _mlService = MLService();
  bool _isProcessing = false;
  List<double> _currentPredictions = [];
  double fps = 0;
  DateTime? lastFrameTime;
  Rect? detectedFace;
  Size cameraImageSize = Size(0, 0);

  final List<String> emotionLabels = [
    'neutral',
    'happy',
    'surprised',
    'sad',
    'anger',
    'disgust',
    'fear',
    'contempt',
  ];

  @override
  void initState() {
    super.initState();
    _mlService.initialize().then((_) => setupCamera());
  }

  Future<void> setupCamera() async {
    final cameras = await availableCameras();
    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
    );

    controller = CameraController(
      front,
      ResolutionPreset.medium,
      imageFormatGroup: ImageFormatGroup.nv21,
    );
    await controller!.initialize();

    controller!.startImageStream((image) async {
      if (mounted) _calculateFPS();
      if (_isProcessing) return;
      _isProcessing = true;

      final result = await _mlService.predict(image, image.width, image.height);

      if (mounted) {
        setState(() {
          _currentPredictions = result;
          detectedFace = _mlService.cachedFace;
          _isProcessing = false;
          cameraImageSize = Size(
            image.width.toDouble(),
            image.height.toDouble(),
          );
        });
      }
    });
  }

  void _calculateFPS() {
    final now = DateTime.now();
    if (lastFrameTime != null) {
      setState(() {
        fps = 1000 / now.difference(lastFrameTime!).inMilliseconds;
      });
    }
    lastFrameTime = now;
  }

  List<EmotionScore> getTop3Emotions() {
    if (_currentPredictions.isEmpty) return [];

    List<EmotionScore> scores = [];

    for (int i = 0; i < _currentPredictions.length; i++) {
      scores.add(EmotionScore(emotionLabels[i], _currentPredictions[i]));
    }

    scores.sort((a, b) => b.score.compareTo(a.score));

    return scores.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(controller!),
          Positioned.fill(
            // ← fills the Stack exactly
            child: CustomPaint(
              painter: FaceOverlayPainter(
                face: detectedFace,
                imageSize: cameraImageSize,
                rotationDegrees: 90,
                isFrontCamera: true,
              ),
            ),
          ),
          Positioned(
            top: 50,
            left: 20,
            child: Container(
              color: Colors.black54,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "FPS: ${fps.toStringAsFixed(1)}",
                    style: const TextStyle(color: Colors.white),
                  ),
                  buildEmotionPanel(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    _mlService.dispose();
    super.dispose();
  }

  Widget buildEmotionPanel() {
    final top3 = getTop3Emotions();

    if (top3.isEmpty) {
      return const Text(
        "Searching for Face...",
        style: TextStyle(
          color: Colors.cyanAccent,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: top3.map((e) {
        return Text(
          "${e.label} ${(e.score * 100).toStringAsFixed(0)}%",
          style: const TextStyle(
            color: Colors.cyanAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        );
      }).toList(),
    );
  }
}
