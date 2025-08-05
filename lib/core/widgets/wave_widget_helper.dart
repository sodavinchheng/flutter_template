import 'package:flutter/material.dart';
import 'package:wave/config.dart';
import 'package:wave/wave.dart';

enum WaveColor {
  green,
  yellow,
  red,
}

List<Color> _getWaveColorList(WaveColor color) {
  switch (color) {
    case WaveColor.green:
      return [
        Colors.green.shade100,
        Colors.green.shade200,
        Colors.green.shade300,
        Colors.green.shade400,
      ];
    case WaveColor.yellow:
      return [
        Colors.yellow.shade100,
        Colors.yellow.shade200,
        Colors.yellow.shade300,
        Colors.yellow.shade400,
      ];
    case WaveColor.red:
      return [
        Colors.red.shade100,
        Colors.red.shade200,
        Colors.red.shade300,
        Colors.red.shade400,
      ];
  }
}

Color _getWaveBackgroundColor(WaveColor color) {
  switch (color) {
    case WaveColor.green:
      return Color.fromRGBO(215, 240, 228, 1);
    case WaveColor.yellow:
      return Color.fromRGBO(245, 225, 186, 1);
    case WaveColor.red:
      return Color.fromRGBO(240, 217, 215, 1);
  }
}

List<double> _getWaveHeightPercentages(double progress) {
  final double _start = 1;
  final double _end = -0.1;
  final double _height = ((_start - _end) * (1 - progress)) - 0.1;

  return [_height, _height, _height, _height];
}

Widget createWaveWidget({
  required BuildContext context,
  required WaveColor color,
  required double progress,
}) {
  return WaveWidget(
    config: CustomConfig(
      colors: _getWaveColorList(color),
      durations: [35000, 19440, 10800, 6000],
      heightPercentages: _getWaveHeightPercentages(progress),
    ),
    backgroundColor: Colors.transparent,
    size: Size(double.infinity, double.infinity),
    waveAmplitude: -7,
  );
}

Widget createRoundedWaveWidget({
  required BuildContext context,
  required WaveColor color,
  required double progress,
}) {
  return Card(
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(100)),
    ),
    color: _getWaveBackgroundColor(color),
    child: AspectRatio(
      aspectRatio: 1,
      child: createWaveWidget(
        context: context,
        color: color,
        progress: progress,
      ),
    ),
  );
}
