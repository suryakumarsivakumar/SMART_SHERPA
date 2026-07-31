import '../../../core/enums/scissors_state.dart';

class ScissorsResult {
  final ScissorsState state;
  final int cutCount;
  final bool completedEvent;

  const ScissorsResult({
    required this.state,
    required this.cutCount,
    required this.completedEvent,
  });
}
