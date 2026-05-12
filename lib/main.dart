import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  final cameras = await availableCameras();
  runApp(DetectorApp(cameras: cameras));
}

class DetectorApp extends StatelessWidget {
  final List<CameraDescription> cameras;
  const DetectorApp({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title          : 'Human Detector',
      debugShowCheckedModeBanner: false,
      theme          : ThemeData.dark(),
      home           : CameraScreen(cameras: cameras),
    );
  }
}
