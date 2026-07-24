import '../../../core/enums/biopsy_state.dart';
import '../../../models/device_data_model.dart';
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

  BiopsyResult processSensors(DeviceDataModel data) {
    bool completedEvent = false;
    final now = DateTime.now();

    switch (_state) {
      case BiopsyState.free:
        // Arm when both sensors are pressed
        if (data.fsr1Pressed && data.fsr2Pressed) {
          _state = BiopsyState.armed;
        }
        break;

      case BiopsyState.armed:
        // Fire only with thumb click (FSR1)
        if (data.fsr1Click) {
          _state = BiopsyState.fired;
          _sampleCount++;
          _firedAt = now;
          completedEvent = true;
        }
        break;

      case BiopsyState.fired:
        // Stay fired for 2 seconds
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
