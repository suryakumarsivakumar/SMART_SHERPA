import '../../../core/enums/bowel_grasper_state.dart';

class BowelGrasperResult {
  final BowelGrasperState state;
  final int holdCount;
  final bool completedEvent;

  const BowelGrasperResult({
    required this.state,
    required this.holdCount,
    required this.completedEvent,
  });
}
