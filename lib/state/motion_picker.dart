import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import '../model/hero_item.dart';

class MotionPicker {
  StreamSubscription<UserAccelerometerEvent>? _subscription;
  Timer? _noEventTimer;
  DateTime? _lastShake;
  final Random _random = Random();

  // RETO UD3 A2: suscribirse al sensor, calcular magnitud, umbral y pausa.
  void start(List<HeroItem> Function() getCatalog, void Function(HeroItem) onShake, void Function(Object) onError) {
    _noEventTimer?.cancel();
    _subscription?.cancel();

    _noEventTimer = Timer(const Duration(seconds: 6), () {
      stop();
      onError(TimeoutException('Sin medidas del acelerometro'));
    });

    _subscription = userAccelerometerEventStream().listen(
        (event) {
          _noEventTimer?.cancel();
          _noEventTimer = null;

          final magnitude = sqrt(
            event.x * event.x + event.y * event.y + event.z * event.z,
          );
          if (magnitude <= 14) return;

          final now = DateTime.now();
          if (_lastShake != null &&
              now
                  .difference(_lastShake!)
                  .inMilliseconds <= 2000) {
            return;
          }
          final catalog = getCatalog();
          if (catalog.isEmpty) return;

          _lastShake = now;
          onShake(catalog[_random.nextInt(catalog.length)]);
        },
      onError: (Object error, StackTrace _) {
        stop();
        onError(error);
      },
      cancelOnError: true,
    );
  }

  Future<void> stop() async {
    _noEventTimer?.cancel();
    _noEventTimer = null;
    await _subscription?.cancel();
    _subscription = null;
  }
}
