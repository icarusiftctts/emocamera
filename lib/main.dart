import 'package:emocamera/ui/screens/camera_stream.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EmoCam',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(),
      home: CameraStream(),
    );
  }
}
