import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get wsUrl =>
      dotenv.env['WS_URL'] ?? 'ws://10.0.2.2:8000/ws/detect';

  static int get frameIntervalMs =>
      int.tryParse(dotenv.env['FRAME_INTERVAL_MS'] ?? '150') ?? 150;
}
