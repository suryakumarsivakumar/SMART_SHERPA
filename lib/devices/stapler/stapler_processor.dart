import '../../../models/device_data_model.dart';
import '../../core/enums/stapler_state.dart';
import 'stapler_result.dart';

class StaplerProcessor {
  StaplerState _state = StaplerState.idle;

  int _fireCount = 0;

  DateTime? _firedAt;

  StaplerResult get result => StaplerResult(
    state: _state,
    fireCount: _fireCount,
    completedEvent: false,
  );

  StaplerResult processSensors(DeviceDataModel data) {
    bool completedEvent = false;
    final now = DateTime.now();

    switch (_state) {
      case StaplerState.idle:
        // Fire when FSR2 is pressed
        if (data.fsr2Pressed) {
          _state = StaplerState.fired;
          _fireCount++;
          _firedAt = now;
          completedEvent = true;
        }
        break;

      case StaplerState.fired:
        // Stay fired for 1 second
        if (_firedAt != null &&
            now.difference(_firedAt!).inMilliseconds >= 1000) {
          _state = StaplerState.idle;
          _firedAt = null;
        }
        break;
    }

    return StaplerResult(
      state: _state,
      fireCount: _fireCount,
      completedEvent: completedEvent,
    );
  }

  void setIdle() {
    _state = StaplerState.idle;
    _firedAt = null;
  }

  void reset() {
    _state = StaplerState.idle;
    _fireCount = 0;
    _firedAt = null;
  }
}
