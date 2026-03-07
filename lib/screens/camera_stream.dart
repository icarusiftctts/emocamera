import 'package:camera/camera.dart';
import 'package:emocamera/ui/colors.dart';
import 'package:emocamera/ui/fonts.dart';
import 'package:flutter/material.dart';

import '../overlays/face_overlay.dart';
import '../services/emotional_score.dart';
import '../services/ml_service.dart';

class CameraStreamTest extends StatefulWidget {
  @override
  _CameraStreamTestState createState() => _CameraStreamTestState();
}

class _CameraStreamTestState extends State<CameraStreamTest>
    with SingleTickerProviderStateMixin {
  CameraController? controller;
  final MLService _mlService = MLService();
  bool _isProcessing = false;
  List<double> _currentPredictions = [];
  double fps = 0;
  DateTime? lastFrameTime;
  Rect? detectedFace;
  Size cameraImageSize = Size(0, 0);
  String lightingMode = "Normal";

  late AnimationController _flickerController;
  late Animation<double> _flickerAnim;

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
    _flickerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _flickerAnim = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(parent: _flickerController, curve: Curves.easeInOut),
    );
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
          lightingMode = _mlService.lightingMode;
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
      backgroundColor: ColoursData.darkBrown,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 10),
              Expanded(child: _buildCameraCard()),
              const SizedBox(height: 10),
              _buildEmotionPanel(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    _mlService.dispose();
    _flickerController.dispose();
    super.dispose();
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: ColoursData.cream,
        border: Border.all(color: ColoursData.warmGold, width: 3),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: ColoursData.warmGold.withOpacity(0.35),
            blurRadius: 10,
          ),
        ],
      ),
      child: FadeTransition(
        opacity: _flickerAnim,
        child: Text(
          'E M O C A M',
          textAlign: TextAlign.center,
          style: AppFonts.photobooth,
        ),
      ),
    );
  }

  // ── CAMERA CARD ───────────────────────────────────────────────────────────

  Widget _buildCameraCard() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: ColoursData.warmGold, width: 3),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 16),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: AspectRatio(
          aspectRatio: controller!.value.aspectRatio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CameraPreview(controller!),
              Positioned.fill(
                child: CustomPaint(
                  painter: FaceOverlayPainter(
                    face: detectedFace,
                    imageSize: cameraImageSize,
                    rotationDegrees: 90,
                    isFrontCamera: true,
                  ),
                ),
              ),
              IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.1,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.45),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── EMOTION PANEL ─────────────────────────────────────────────────────────

  Widget _buildEmotionPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ColoursData.richBrown,
        border: Border.all(color: ColoursData.warmGold, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_buildEmotionReadout(), _buildMetaBadges()],
      ),
    );
  }

  Widget _buildEmotionReadout() {
    final top3 = getTop3Emotions();

    if (top3.isEmpty) {
      return Text('Scanning for face...', style: AppFonts.scanning);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: top3.asMap().entries.map((entry) {
        final i = entry.key;
        final score = entry.value;
        final pct = (score.score * 100).toStringAsFixed(0);
        return Text(
          '${score.label.padRight(11)} $pct%',
          style: i == 0 ? AppFonts.emotionsFirst : AppFonts.emotionsRest,
        );
      }).toList(),
    );
  }

  Widget _buildMetaBadges() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _badge('FPS  ${fps.toStringAsFixed(1)}'),
        const SizedBox(height: 4),
        _badge(lightingMode),
      ],
    );
  }

  Widget _badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ColoursData.darkBrown,
        border: Border.all(color: ColoursData.olive),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: AppFonts.badge),
    );
  }
}
