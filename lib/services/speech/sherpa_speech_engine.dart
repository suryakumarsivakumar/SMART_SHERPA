import 'dart:async';
import 'dart:typed_data';
import '../wifi/audio_service.dart';
import 'sherpa_vad_service.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart';
import 'speech_engine.dart';
import 'speech_result.dart';
import 'sherpa_utils.dart';

class SherpaSpeechEngine implements SpeechEngine {
  //------------------------------------------------------------
  // Sherpa Recognizer
  //------------------------------------------------------------

  late final OnlineRecognizer _recognizer;

  late OnlineStream _stream;

  //------------------------------------------------------------
  // Voice Activity Detector
  //------------------------------------------------------------

  final SherpaVadService _vad = SherpaVadService();

  //------------------------------------------------------------
  // ESP32 Audio
  //------------------------------------------------------------

  final AudioService _audioService = AudioService();

  //------------------------------------------------------------
  // Result Stream
  //------------------------------------------------------------

  final StreamController<SpeechResult> _controller =
      StreamController.broadcast();

  @override
  Stream<SpeechResult> get resultStream => _controller.stream;

  //------------------------------------------------------------
  // Internal State
  //------------------------------------------------------------

  bool _initialized = false;

  bool _running = false;

  static const int _sampleRate = 16000;

  //------------------------------------------------------------
  // Initialize
  //------------------------------------------------------------

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    initBindings();

    //----------------------------------------------------------
    // Copy Zipformer Model
    //----------------------------------------------------------

    final encoder = await copyAssetFile(
      "assets/models/sherpa-onnx-streaming-zipformer-en-2023-06-26/encoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx",
    );

    final decoder = await copyAssetFile(
      "assets/models/sherpa-onnx-streaming-zipformer-en-2023-06-26/decoder-epoch-99-avg-1-chunk-16-left-128.int8.onnx",
    );

    final joiner = await copyAssetFile(
      "assets/models/sherpa-onnx-streaming-zipformer-en-2023-06-26/joiner-epoch-99-avg-1-chunk-16-left-128.int8.onnx",
    );

    final tokens = await copyAssetFile(
      "assets/models/sherpa-onnx-streaming-zipformer-en-2023-06-26/tokens.txt",
    );

    final bpe = await copyAssetFile(
      "assets/models/sherpa-onnx-streaming-zipformer-en-2023-06-26/bpe.model",
    );

    //----------------------------------------------------------
    // Initialize Silero VAD
    //----------------------------------------------------------

    await _vad.initialize();

    //----------------------------------------------------------
    // Configure Zipformer Recognizer
    //----------------------------------------------------------

    final recognizerConfig = OnlineRecognizerConfig(
      feat: const FeatureConfig(sampleRate: 16000, featureDim: 80),

      model: OnlineModelConfig(
        transducer: OnlineTransducerModelConfig(
          encoder: encoder,
          decoder: decoder,
          joiner: joiner,
        ),

        tokens: tokens,

        modelType: "zipformer2",

        modelingUnit: "bpe",

        bpeVocab: bpe,

        numThreads: 2,

        provider: "cpu",

        debug: false,
      ),

      ruleFsts: "",
    );

    //----------------------------------------------------------
    // Create recognizer
    //----------------------------------------------------------

    _recognizer = OnlineRecognizer(recognizerConfig);

    _stream = _recognizer.createStream();

    _initialized = true;
  }

  //--------------------------------------------------------
  // Start Recognition
  //--------------------------------------------------------

  @override
  Future<void> start() async {
    if (!_initialized) {
      await initialize();
    }

    if (_running) return;

    _running = true;

    while (_running) {
      try {
        //--------------------------------------------------
        // Receive PCM from ESP32
        //--------------------------------------------------

        final Int16List? pcm = await _audioService.getPCM();

        if (!_running) break;

        if (pcm == null || pcm.isEmpty) {
          await Future.delayed(const Duration(milliseconds: 5));
          continue;
        }

        //--------------------------------------------------
        // Convert Int16 -> Float32
        //--------------------------------------------------

        final Float32List samples = convertBytesToFloat32(
          Uint8List.view(pcm.buffer),
        );

        //--------------------------------------------------
        // Feed Silero VAD
        //--------------------------------------------------

        _vad.acceptWaveform(samples);

        //--------------------------------------------------
        // No complete speech yet
        //--------------------------------------------------

        if (!_vad.hasSpeechSegment) {
          continue;
        }

        //--------------------------------------------------
        // Process every completed speech segment
        //--------------------------------------------------

        while (_vad.hasSpeechSegment) {
          final segment = _vad.popSegment();

          final duration = segment.samples.length / 16000.0;

          print("");
          print("================================");
          print("SEGMENT READY");
          print("Duration : ${duration.toStringAsFixed(2)} sec");
          print("Samples  : ${segment.samples.length}");
          print("================================");

          await _decodeSpeechSegment(segment.samples);
        }
      } catch (e) {
        print("Speech Engine Error : $e");

        await Future.delayed(const Duration(milliseconds: 20));
      }
    }

    //------------------------------------------------------
    // Flush remaining speech when stopping
    //------------------------------------------------------

    _vad.flush();

    while (_vad.hasSpeechSegment) {
      final segment = _vad.popSegment();

      await _decodeSpeechSegment(segment.samples);
    }
  }

  //--------------------------------------------------------
  // Decode One Speech Segment
  //--------------------------------------------------------

  Future<void> _decodeSpeechSegment(Float32List samples) async {
    //------------------------------------------------------
    // Ignore empty speech
    //------------------------------------------------------

    if (samples.isEmpty) {
      return;
    }

    //------------------------------------------------------
    // Create new recognition stream
    //------------------------------------------------------

    //------------------------------------------------------
    // Feed speech segment
    //------------------------------------------------------

    _stream.acceptWaveform(samples: samples, sampleRate: _sampleRate);

    //------------------------------------------------------
    // Tell Sherpa input is finished
    //------------------------------------------------------

    _stream.inputFinished();

    //------------------------------------------------------
    // Decode until finished
    //------------------------------------------------------

    while (_recognizer.isReady(_stream)) {
      _recognizer.decode(_stream);
    }

    //------------------------------------------------------
    // Read final result
    //------------------------------------------------------

    final result = _recognizer.getResult(_stream);

    final text = result.text.trim();
    print("");
    print("========================================");
    print("SHERPA OUTPUT");
    print("----------------------------------------");
    print("RAW SHERPA : $text");
    print("========================================");
    //------------------------------------------------------
    // Emit only non-empty commands
    //------------------------------------------------------

    if (text.isNotEmpty) {
      print("");
      print("======================================");
      print("VOICE COMMAND");
      print(text);
      print("======================================");

      _controller.add(SpeechResult(text: text, confidence: 1.0, isFinal: true));
    }

    //------------------------------------------------------
    // Release stream
    //------------------------------------------------------

    _stream.free();
  }

  //--------------------------------------------------------
  // Stop Recognition
  //--------------------------------------------------------

  @override
  Future<void> stop() async {
    _running = false;
  }

  //--------------------------------------------------------
  // Dispose
  //--------------------------------------------------------

  void dispose() {
    _running = false;

    _vad.dispose();

    _recognizer.free();

    _controller.close();
  }

  //--------------------------------------------------------
  // Save Float32 samples as WAV
  //--------------------------------------------------------

  //--------------------------------------------------------
  // Float32 -> WAV
  //--------------------------------------------------------

  //--------------------------------------------------------
  // Status
  //--------------------------------------------------------

  bool get isRunning => _running;

  bool get isInitialized => _initialized;
}
