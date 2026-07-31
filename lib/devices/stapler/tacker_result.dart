import '../../core/enums/tacker_state.dart';

class TackerResult {
  final TackerState state;

  final int fireCount;

  final bool completedEvent;

  final double durationMs;

  const TackerResult({
    required this.state,
    required this.fireCount,
    required this.completedEvent,
    this.durationMs = 0,
  });
}
