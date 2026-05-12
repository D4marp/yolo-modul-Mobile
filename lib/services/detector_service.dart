import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/env.dart';

class Detection {
  final int x1, y1, x2, y2;
  final double confidence;

  Detection({
    required this.x1, required this.y1,
    required this.x2, required this.y2,
    required this.confidence,
  });

  factory Detection.fromJson(Map<String, dynamic> j) => Detection(
    x1: j['x1'], y1: j['y1'], x2: j['x2'], y2: j['y2'],
    confidence: (j['confidence'] as num).toDouble(),
  );
}

class DetectionResult {
  final int personCount;
  final List<Detection> detections;
  final int inferenceMs;

  DetectionResult({
    required this.personCount,
    required this.detections,
    required this.inferenceMs,
  });

  factory DetectionResult.fromJson(Map<String, dynamic> j) => DetectionResult(
    personCount : j['person_count'],
    detections  : (j['detections'] as List)
        .map((d) => Detection.fromJson(d))
        .toList(),
    inferenceMs : j['inference_ms'],
  );
}

class DetectorService {
  WebSocketChannel? _channel;
  final _controller = StreamController<DetectionResult>.broadcast();

  Stream<DetectionResult> get stream => _controller.stream;

  void connect() {
    final uri = Uri.parse('${Env.wsUrl}?source=mobile');
    _channel  = WebSocketChannel.connect(uri);

    _channel!.stream.listen(
      (data) {
        final json   = jsonDecode(data as String);
        final result = DetectionResult.fromJson(json);
        _controller.add(result);
      },
      onError: (_) => dispose(),
      onDone : () => dispose(),
    );
  }

  void sendFrame(Uint8List jpegBytes) {
    try {
      _channel?.sink.add(jpegBytes);
    } catch (_) {}
  }

  void dispose() {
    _channel?.sink.close();
    _controller.close();
  }
}
