import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

StreamSubscription<GyroscopeEvent> listenForTurns(
  void Function(double, double) move,
  void Function() unavailable,
) {
  var previous = DateTime.now();
  return gyroscopeEventStream(
    samplingPeriod: SensorInterval.gameInterval,
  ).listen(
    (e) {
      final now = DateTime.now();
      final dt =
          now.difference(previous).inMicroseconds.clamp(0, 60000) / 1000000;
      previous = now;
      move(-e.x * dt, e.y * dt);
    },
    onError: (_) => unavailable(),
    cancelOnError: true,
  );
}
