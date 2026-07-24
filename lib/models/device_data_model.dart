class DeviceDataModel {
  // Battery
  final double batteryVoltage;
  final int batteryPercent;
  final bool batteryLow;
  final bool batteryCritical;

  // FSR 1
  final int fsr1Value;
  final String fsr1State;
  final bool fsr1Pressed;
  final bool fsr1Click;

  // FSR 2
  final int fsr2Value;
  final String fsr2State;
  final bool fsr2Pressed;
  final bool fsr2Click;

  // Audio
  final double audioRms;
  final int audioPeak;
  final int audioBufferFill;
  final int audioDroppedSamples;

  // Device
  final int uptime;

  final DateTime timestamp;

  DeviceDataModel({
    required this.batteryVoltage,
    required this.batteryPercent,
    required this.batteryLow,
    required this.batteryCritical,

    required this.fsr1Value,
    required this.fsr1State,
    required this.fsr1Pressed,
    required this.fsr1Click,

    required this.fsr2Value,
    required this.fsr2State,
    required this.fsr2Pressed,
    required this.fsr2Click,

    required this.audioRms,
    required this.audioPeak,
    required this.audioBufferFill,
    required this.audioDroppedSamples,

    required this.uptime,

    required this.timestamp,
  });

  factory DeviceDataModel.fromJson(Map<String, dynamic> json) {
    final battery = json['battery'] ?? {};
    final fsr1 = json['fsr1'] ?? {};
    final fsr2 = json['fsr2'] ?? {};
    final audio = json['audio'] ?? {};

    return DeviceDataModel(
      batteryVoltage: (battery['voltage'] ?? 0).toDouble(),
      batteryPercent: battery['percent'] ?? 0,
      batteryLow: battery['low'] ?? false,
      batteryCritical: battery['critical'] ?? false,

      fsr1Value: fsr1['value'] ?? 0,
      fsr1State: fsr1['state'] ?? "No Press",
      fsr1Pressed: fsr1['pressed'] ?? false,
      fsr1Click: fsr1['click'] ?? false,

      fsr2Value: fsr2['value'] ?? 0,
      fsr2State: fsr2['state'] ?? "No Press",
      fsr2Pressed: fsr2['pressed'] ?? false,
      fsr2Click: fsr2['click'] ?? false,

      audioRms: (audio['rms'] ?? 0).toDouble(),
      audioPeak: audio['peak'] ?? 0,
      audioBufferFill: audio['bufferFill'] ?? 0,
      audioDroppedSamples: audio['droppedSamples'] ?? 0,

      uptime: json['uptime'] ?? 0,

      timestamp: DateTime.now(),
    );
  }
}
