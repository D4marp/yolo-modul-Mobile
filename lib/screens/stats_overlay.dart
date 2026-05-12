import 'package:flutter/material.dart';
import '../services/detector_service.dart';

class StatsOverlay extends StatelessWidget {
  final DetectionResult result;
  const StatsOverlay({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color       : Colors.black.withOpacity(0.65),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '👤 ${result.personCount} orang  •  ${result.inferenceMs}ms',
          style: const TextStyle(
            color     : Colors.white,
            fontSize  : 13,
            fontFamily: 'monospace',
          ),
        ),
      ),
    );
  }
}
