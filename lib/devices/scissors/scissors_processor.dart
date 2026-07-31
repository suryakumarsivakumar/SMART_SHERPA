import '../../../services/sensor/sensor_processor.dart';
import '../../core/enums/scissors_state.dart';
import 'scissors_result.dart';

class ScissorsProcessor {
  ScissorsState _state = ScissorsState.free;

  int _cutCount = 0;

  DateTime? _cutStartedAt;

  ScissorsResult get result =>
      ScissorsResult(state: _state, cutCount: _cutCount, completedEvent: false);

  ScissorsResult processSensors(SensorResult sensor) {
    bool completedEvent = false;
    final now = DateTime.now();

    switch (_state) {
      case ScissorsState.free:
        if (sensor.fsr1.pressed) {
          _state = ScissorsState.cut;
          _cutCount++;
          _cutStartedAt = now;
          completedEvent = true;
        }
        break;

      case ScissorsState.cut:
        if (_cutStartedAt != null &&
            now.difference(_cutStartedAt!).inMilliseconds >= 1000) {
          _state = ScissorsState.free;
          _cutStartedAt = null;
        }
        break;
    }

    return ScissorsResult(
      state: _state,
      cutCount: _cutCount,
      completedEvent: completedEvent,
    );
  }

  void setFree() {
    _state = ScissorsState.free;
    _cutStartedAt = null;
  }

  void reset() {
    _state = ScissorsState.free;
    _cutCount = 0;
    _cutStartedAt = null;
  }
}
