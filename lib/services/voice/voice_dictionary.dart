import '../../devices/registry/device_type.dart';

import 'voice_command.dart';

/// =============================================================
/// SMART Voice Dictionary
///
/// Pure knowledge base.
///
/// No algorithms.
/// No parsing.
/// No matching.
///
/// =============================================================
class VoiceDictionary {
  VoiceDictionary._();

  //------------------------------------------------------------
  // Wake Words
  //------------------------------------------------------------

  static const List<String> wakeWords = [
    "smart",
    "smat",
    "s mart",
    "smartt",
    "hey smart",
    "okay smart",
    "ok smart",
  ];
  //------------------------------------------------------------
  // Instrument Vocabulary
  //------------------------------------------------------------

  static const Map<DeviceType, List<String>> instruments = {
    DeviceType.biopsyGun: [
      "biopsy",
      "biopsy gun",
      "bio see",
      "biosea",
      "buy up see",
      "buyopsy",
      "byopsy",
      "bio c",
      "bio",
      "gun",
    ],

    DeviceType.bowelGrasper: [
      "bowel grasper",
      "bowl grasper",
      "boel grasper",
      "bobo grasper",
      "grasper",
      "grassper",
      "grasperr",
    ],

    DeviceType.scissors: ["scissors", "scissor", "sissor", "scisors", "scisor"],

    DeviceType.tacker: ["tacker", "taker", "tracker", "tacar"],

    DeviceType.suction: ["suction", "section", "sucktion", "suction device"],

    DeviceType.clipApplier: ["clip applier", "clip", "applier"],

    DeviceType.needleHolder: ["needle holder", "needle", "holder"],

    DeviceType.forceps: ["forceps", "forseps", "forcep"],
    DeviceType.dissector: ["dissector", "dissector device", "dissector tool"],

    DeviceType.trocar: ["trocar", "troaker", "troker"],
  };

  //------------------------------------------------------------
  // Procedure Commands
  //------------------------------------------------------------

  static const Map<VoiceCommandType, List<String>> procedures = {
    VoiceCommandType.startProcedure: [
      "start",
      "start procedure",
      "begin",
      "begin procedure",
      "start surgery",
    ],

    VoiceCommandType.pauseProcedure: ["pause", "hold", "pause procedure"],

    VoiceCommandType.resumeProcedure: [
      "resume",
      "continue",
      "continue procedure",
      "resume procedure",
      "restart",
    ],

    VoiceCommandType.endProcedure: [
      "stop",
      "finish",
      "end",
      "finish procedure",
      "end procedure",
      "stop procedure",
      "end surgery",
    ],

    VoiceCommandType.generatePdf: [
      "generate pdf",
      "create pdf",
      "report",
      "generate report",
      "export report",
    ],

    VoiceCommandType.openHistory: ["history", "open history", "show history"],
  };

  //------------------------------------------------------------
  // Phrase Aliases
  //------------------------------------------------------------

  static const Map<String, String> phraseAliases = {
    "bio see": "biopsy",
    "bio sea": "biopsy",
    "bio c": "biopsy",
    "buy up see": "biopsy",
    "buy upsea": "biopsy",
    "buyopsy": "biopsy",
    "buy see": "biopsy",
    "bio psi": "biopsy",
    "by op see": "biopsy",

    "bowl grasper": "bowel grasper",
    "boel grasper": "bowel grasper",
    "bobo grasper": "bowel grasper",
    "bowel grassper": "bowel grasper",
    "bowl grassper": "bowel grasper",

    "start surgery": "start procedure",
    "begin surgery": "start procedure",
    "continue surgery": "resume procedure",
    "resume surgery": "resume procedure",
    "finish surgery": "end procedure",
    "stop surgery": "end procedure",
  };

  //------------------------------------------------------------
  // Word Aliases
  //------------------------------------------------------------

  static const Map<String, String> wordAliases = {
    "smat": "smart",
    "smartt": "smart",

    "bio": "biopsy",
    "biosee": "biopsy",
    "biosea": "biopsy",
    "buyopsy": "biopsy",
    "byopsy": "biopsy",

    "bowl": "bowel",
    "boel": "bowel",
    "bobo": "bowel",

    "grassper": "grasper",
    "grasperr": "grasper",

    "scissor": "scissors",
    "sissor": "scissors",
    "scisor": "scissors",
    "scisors": "scissors",

    "taker": "tacker",
    "tracker": "tacker",
    "tacar": "tacker",

    "section": "suction",
    "sucktion": "suction",

    "begin": "start",
    "restart": "resume",
    "continue": "resume",
    "finish": "end",
    "stop": "end",
    "hold": "pause",
  };

  //------------------------------------------------------------
  // Word Weights
  //------------------------------------------------------------

  static const Map<String, double> wordWeights = {
    "smart": 4.0,

    "biopsy": 10.0,
    "bowel": 6.0,
    "grasper": 6.0,
    "scissors": 10.0,
    "tacker": 10.0,
    "suction": 10.0,
    "forceps": 10.0,
    "needle": 6.0,
    "holder": 6.0,
    "clip": 8.0,
    "applier": 8.0,
    "start": 8.0,
    "pause": 8.0,
    "resume": 8.0,
    "end": 8.0,
    "procedure": 4.0,
  };
}
