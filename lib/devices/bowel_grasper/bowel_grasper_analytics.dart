import '../../graphs/models/event_force.dart';
import '../../models/timeline_event_model.dart';
import '../core/procedure_analytics.dart';

class BowelGrasperAnalytics implements ProcedureAnalytics {
  final List<EventForce> _forceHistory = [];

  final List<TimelineEventModel> _timeline = [];

  List<EventForce> get forceHistory => List.unmodifiable(_forceHistory);

  List<TimelineEventModel> get timeline => List.unmodifiable(_timeline);

  @override
  void recordEvent({
    required int eventNumber,
    required double peakForce,
    required DateTime timestamp,
  }) {
    addHold(
      holdNumber: eventNumber,
      peakForce: peakForce,
      timestamp: timestamp,
    );
  }

  void addHold({
    required int holdNumber,
    required double peakForce,
    required DateTime timestamp,
  }) {
    if (holdNumber <= 0) return;

    if (_forceHistory.isNotEmpty && _forceHistory.last.event == holdNumber) {
      return;
    }

    _forceHistory.add(EventForce(event: holdNumber, peakForce: peakForce));

    _timeline.add(
      TimelineEventModel(
        device: "Bowel Grasper",
        event: "Hold $holdNumber Completed",
        timestamp: timestamp,
      ),
    );
  }

  @override
  void clear() {
    _forceHistory.clear();
    _timeline.clear();
  }
}
