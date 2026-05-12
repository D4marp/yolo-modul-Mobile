import 'dart:async';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import '../config/env.dart';
import '../services/detector_service.dart';
import 'stats_overlay.dart';

class CameraScreen extends StatefulWidget {
  final List<CameraDescription> cameras;
  const CameraScreen({super.key, required this.cameras});

  @override State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  final _svc   = DetectorService();
  Timer?       _timer;
  DetectionResult? _result;
  bool         _sending = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _svc.connect();
    _svc.stream.listen((r) => setState(() => _result = r));
  }

  Future<void> _initCamera() async {
    _controller = CameraController(
      widget.cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    await _controller.initialize();
    if (!mounted) return;
    setState(() {});

    _timer = Timer.periodic(
      Duration(milliseconds: Env.frameIntervalMs),
      (_) => _captureAndSend(),
    );
  }

  Future<void> _captureAndSend() async {
    if (_sending || !_controller.value.isInitialized) return;
    _sending = true;
    try {
      final xFile = await _controller.takePicture();
      final bytes = await xFile.readAsBytes();

      final decoded = img.decodeImage(bytes);
      if (decoded == null) return;
      final resized  = img.copyResize(decoded, width: 640, height: 480);
      final jpeg     = Uint8List.fromList(img.encodeJpg(resized, quality: 70));

      _svc.sendFrame(jpeg);
    } finally {
      _sending = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _svc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width : _controller.value.previewSize!.height,
                height: _controller.value.previewSize!.width,
                child : CameraPreview(_controller),
              ),
            ),
          ),
          if (_result != null)
            CustomPaint(
              size: MediaQuery.of(context).size,
              painter: BoxPainter(
                detections  : _result!.detections,
                frameWidth  : 640,
                frameHeight : 480,
              ),
            ),
          if (_result != null)
            StatsOverlay(result: _result!),
        ],
      ),
    );
  }
}

class BoxPainter extends CustomPainter {
  final List<Detection> detections;
  final int frameWidth, frameHeight;

  BoxPainter({
    required this.detections,
    required this.frameWidth,
    required this.frameHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width  / frameWidth;
    final scaleY = size.height / frameHeight;

    final boxPaint = Paint()
      ..color       = Colors.red
      ..strokeWidth = 2.5
      ..style       = PaintingStyle.stroke;

    final bgPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    for (final d in detections) {
      final rect = Rect.fromLTRB(
        d.x1 * scaleX, d.y1 * scaleY,
        d.x2 * scaleX, d.y2 * scaleY,
      );
      canvas.drawRect(rect, boxPaint);

      final label = 'Person ${(d.confidence * 100).toStringAsFixed(0)}%';
      final tp    = TextPainter(
        text: TextSpan(
          text  : ' $label ',
          style : const TextStyle(color: Colors.white, fontSize: 12),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.drawRect(
        Rect.fromLTWH(rect.left, rect.top - 20, tp.width, 20),
        bgPaint,
      );
      tp.paint(canvas, Offset(rect.left, rect.top - 20));
    }
  }

  @override
  bool shouldRepaint(BoxPainter old) => old.detections != detections;
}
