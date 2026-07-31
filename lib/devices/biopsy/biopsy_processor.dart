import '../../../core/enums/biopsy_state.dart';
import '../../../services/sensor/sensor_processor.dart';
import 'biopsy_result.dart';

class BiopsyProcessor {
  BiopsyState _state = BiopsyState.free;

  int _sampleCount = 0;

  DateTime? _firedAt;

  BiopsyResult get result => BiopsyResult(
    state: _state,
    sampleCount: _sampleCount,
    completedEvent: false,
  );

  BiopsyResult processSensors(SensorResult sensor) {
    bool completedEvent = false;
    final now = DateTime.now();

    switch (_state) {
      // -------------------------------------------------
      // FREE -> ARMED
      // Either thumb OR index click arms the biopsy gun
      // -------------------------------------------------
      case BiopsyState.free:
        if (sensor.fsr1.pressed || sensor.fsr2.pressed) {
          _state = BiopsyState.armed;
        }
        break;

      // -------------------------------------------------
      // ARMED -> FIRED
      // Only thumb click (FSR1) fires the gun
      // -------------------------------------------------
      case BiopsyState.armed:
        if (sensor.fsr1.pressed) {
          _state = BiopsyState.fired;
          _sampleCount++;
          _firedAt = now;
          completedEvent = true;
        }
        break;

      // -------------------------------------------------
      // FIRED -> FREE
      // Automatically return to FREE after 2 seconds
      // -------------------------------------------------
      case BiopsyState.fired:
        if (_firedAt != null &&
            now.difference(_firedAt!).inMilliseconds >= 2000) {
          _state = BiopsyState.free;
          _firedAt = null;
        }
        break;
    }

    return BiopsyResult(
      state: _state,
      sampleCount: _sampleCount,
      completedEvent: completedEvent,
      durationMs: _firedAt == null
          ? 0
          : now.difference(_firedAt!).inMilliseconds,
    );
  }

  void setFree() {
    _state = BiopsyState.free;
    _firedAt = null;
  }

  void reset() {
    _state = BiopsyState.free;
    _sampleCount = 0;
    _firedAt = null;
  }
}
