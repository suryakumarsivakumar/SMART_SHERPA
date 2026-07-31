import '../../models/device_data_model.dart';
import 'sensor_thresholds.dart';

/// Generic state of a single FSR sensor.
class SensorState {
  final int value;

  /// True while the sensor is currently being pressed.
  final bool isPressed;

  /// True only on the frame the sensor becomes pressed.
  final bool pressed;

  /// True only on the frame the sensor is released.
  final bool released;

  /// True only on the release frame.
  final bool click;

  final bool longPress;

  const SensorState({
    required this.value,
    required this.isPressed,
    required this.pressed,
    required this.released,
    required this.click,
    required this.longPress,
  });
}

/// Result returned after processing both FSR sensors.
class SensorResult {
  final SensorState fsr1;
  final SensorState fsr2;

  const SensorResult({required this.fsr1, required this.fsr2});
}

class SensorProcessor {
  SensorProcessor({required SensorThresholds thresholds})
    : _thresholds = thresholds;

  final SensorThresholds _thresholds;

  bool _previousPressed1 = false;
  bool _previousPressed2 = false;

  DateTime? _pressedAt1;
  DateTime? _pressedAt2;

  SensorResult process(DeviceDataModel data) {
    final now = DateTime.now();

    final fsr1 = _processSingle(
      value: data.fsr1Value,
      previousPressed: _previousPressed1,
      pressedAt: _pressedAt1,
      now: now,
    );

    _previousPressed1 = fsr1.currentPressed;
    _pressedAt1 = fsr1.newPressedAt;

    final fsr2 = _processSingle(
      value: data.fsr2Value,
      previousPressed: _previousPressed2,
      pressedAt: _pressedAt2,
      now: now,
    );

    _previousPressed2 = fsr2.currentPressed;
    _pressedAt2 = fsr2.newPressedAt;

    return SensorResult(fsr1: fsr1.state, fsr2: fsr2.state);
  }

  _SingleResult _processSingle({
    required int value,
    required bool previousPressed,
    required DateTime? pressedAt,
    required DateTime now,
  }) {
    final currentPressed = value >= _thresholds.pressThreshold;

    final pressed = currentPressed && !previousPressed;
    final released = !currentPressed && previousPressed;

    // A click is generated when the button is released.
    final click = released;

    DateTime? newPressedAt = pressedAt;

    if (pressed) {
      newPressedAt = now;
    }

    if (released) {
      newPressedAt = null;
    }

    bool longPress = false;

    if (currentPressed && newPressedAt != null) {
      longPress = now.difference(newPressedAt) >= _thresholds.longPressDuration;
    }
    return _SingleResult(
      currentPressed: currentPressed,
      newPressedAt: newPressedAt,
      state: SensorState(
        value: value,
        isPressed: currentPressed,
        pressed: pressed,
        released: released,
        click: click,
        longPress: longPress,
      ),
    );
  }
}

class _SingleResult {
  final bool currentPressed;
  final DateTime? newPressedAt;
  final SensorState state;

  const _SingleResult({
    required this.currentPressed,
    required this.newPressedAt,
    required this.state,
  });
}
