import 'dart:io';
import 'dart:typed_data';

class WavService {
  static const int sampleRate = 16000;
  static const int bitsPerSample = 16;
  static const int channels = 1;

  Future<File?> saveWav(List<int> pcmBytes) async {
    try {
      final wavBytes = _buildWavFile(pcmBytes);

      // Save directly to the Downloads folder
      final dir = Directory('/storage/emulated/0/Download');

      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final file = File(
        '${dir.path}/SMART_Test_${DateTime.now().millisecondsSinceEpoch}.wav',
      );

      await file.writeAsBytes(wavBytes);

      print("WAV Saved To:");
      print(file.path);

      return file;
    } catch (e) {
      print("WAV Save Error: $e");
      return null;
    }
  }

  List<int> _buildWavFile(List<int> pcmBytes) {
    final dataLength = pcmBytes.length;
    final fileLength = dataLength + 36;

    final bytes = BytesBuilder();

    // RIFF Header
    bytes.add(_ascii("RIFF"));
    bytes.add(_int32(fileLength));
    bytes.add(_ascii("WAVE"));

    // fmt Chunk
    bytes.add(_ascii("fmt "));
    bytes.add(_int32(16));
    bytes.add(_int16(1)); // PCM
    bytes.add(_int16(channels));
    bytes.add(_int32(sampleRate));

    final byteRate = sampleRate * channels * bitsPerSample ~/ 8;
    bytes.add(_int32(byteRate));

    final blockAlign = channels * bitsPerSample ~/ 8;
    bytes.add(_int16(blockAlign));

    bytes.add(_int16(bitsPerSample));

    // data Chunk
    bytes.add(_ascii("data"));
    bytes.add(_int32(dataLength));

    bytes.add(pcmBytes);

    return bytes.toBytes();
  }

  List<int> _ascii(String value) {
    return value.codeUnits;
  }

  List<int> _int16(int value) {
    final data = ByteData(2);
    data.setUint16(0, value, Endian.little);
    return data.buffer.asUint8List();
  }

  List<int> _int32(int value) {
    final data = ByteData(4);
    data.setUint32(0, value, Endian.little);
    return data.buffer.asUint8List();
  }
}
