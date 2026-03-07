import 'dart:math' as math;

import 'package:emocamera/ui/colors.dart';
import 'package:flutter/material.dart';

class FaceOverlayPainter extends CustomPainter {
  final Rect? face;
  final Size imageSize; // Raw camera sensor size (e.g. 480x640)
  final int rotationDegrees; // 90 for Android front camera
  final bool isFrontCamera;

  FaceOverlayPainter({
    required this.face,
    required this.imageSize,
    this.rotationDegrees = 90,
    this.isFrontCamera = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (face == null || size.isEmpty) return;

    // Sensor is rotated 90/270°, so logical width/height are swapped
    final bool isRotated = rotationDegrees == 90 || rotationDegrees == 270;
    final double logicalW = isRotated ? imageSize.height : imageSize.width;
    final double logicalH = isRotated ? imageSize.width : imageSize.height;

    // CameraPreview uses BoxFit.cover
    final double scale = math.max(
      size.width / logicalW,
      size.height / logicalH,
    );

    final double dx = (logicalW * scale - size.width) / 2;
    final double dy = (logicalH * scale - size.height) / 2;

    double left = face!.left * scale - dx;
    double top = face!.top * scale - dy;
    double right = face!.right * scale - dx;
    double bottom = face!.bottom * scale - dy;

    // Front camera: mirror horizontally
    if (isFrontCamera) {
      final l = size.width - right;
      final r = size.width - left;
      left = l;
      right = r;
    }

    final paint = Paint()
      ..color = ColoursData.cream
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(left, top, right, bottom),
        const Radius.circular(12),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant FaceOverlayPainter oldDelegate) {
    return oldDelegate.face != face ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.rotationDegrees != rotationDegrees;
  }
}
