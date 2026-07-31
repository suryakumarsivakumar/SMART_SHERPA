import '../../../services/sensor/sensor_processor.dart';
import '../../core/enums/tacker_state.dart';
import 'tacker_result.dart';

class TackerProcessor {
  TackerState _state = TackerState.idle;

  int _fireCount = 0;

  DateTime? _firedAt;

  TackerResult get result =>
      TackerResult(state: _state, fireCount: _fireCount, completedEvent: false);

  TackerResult processSensors(SensorResult sensor) {
    bool completedEvent = false;
    final now = DateTime.now();

    switch (_state) {
      case TackerState.idle:
        // Fire when FSR2 is pressed
        if (sensor.fsr2.pressed) {
          _state = TackerState.fired;
          _fireCount++;
          _firedAt = now;
          completedEvent = true;
        }
        break;

      case TackerState.fired:
        // Stay fired for 1 second
        if (_firedAt != null &&
            now.difference(_firedAt!).inMilliseconds >= 1000) {
          _state = TackerState.idle;
          _firedAt = null;
        }
        break;
    }

    return TackerResult(
      state: _state,
      fireCount: _fireCount,
      completedEvent: completedEvent,
    );
  }

  void setIdle() {
    _state = TackerState.idle;
    _firedAt = null;
  }

  void reset() {
    _state = TackerState.idle;
    _fireCount = 0;
    _firedAt = null;
  }
}
