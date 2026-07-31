import '../../../services/sensor/sensor_processor.dart';
import '../../core/enums/bowel_grasper_state.dart';
import 'bowel_grasper_result.dart';

class BowelGrasperProcessor {
  BowelGrasperState _state = BowelGrasperState.release;

  int _holdCount = 0;

  DateTime? _holdStartedAt;

  BowelGrasperResult get result => BowelGrasperResult(
    state: _state,
    holdCount: _holdCount,
    completedEvent: false,
  );

  BowelGrasperResult processSensors(SensorResult sensor) {
    bool completedEvent = false;
    final now = DateTime.now();

    switch (_state) {
      case BowelGrasperState.release:
        if (sensor.fsr1.pressed) {
          _state = BowelGrasperState.hold;
          _holdCount++;
          _holdStartedAt = now;
          completedEvent = true;
        }
        break;

      case BowelGrasperState.hold:
        if (_holdStartedAt != null &&
            now.difference(_holdStartedAt!).inMilliseconds >= 1000) {
          _state = BowelGrasperState.release;
          _holdStartedAt = null;
        }
        break;
    }

    return BowelGrasperResult(
      state: _state,
      holdCount: _holdCount,
      completedEvent: completedEvent,
    );
  }

  void setRelease() {
    _state = BowelGrasperState.release;
    _holdStartedAt = null;
  }

  void reset() {
    _state = BowelGrasperState.release;
    _holdCount = 0;
    _holdStartedAt = null;
  }
}
