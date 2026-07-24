import 'dart:typed_data';
import 'package:http/http.dart' as http;

class AudioService {
  static const String baseIp = '192.168.4.1';

  static String get pcmUrl => 'http://$baseIp/pcm';

  Future<Int16List?> getPCM() async {
    try {
      final response = await http.get(Uri.parse(pcmUrl));

      if (response.statusCode != 200) {
        print('HTTP Error: ${response.statusCode}');
        return null;
      }

      final bytes = response.bodyBytes;

      print("Packet Size : ${bytes.length} bytes");

      return Int16List.view(bytes.buffer);
    } catch (e) {
      print("Audio Error : $e");
      return null;
    }
  }

  Future<List<int>> recordPCM({int seconds = 10}) async {
    const sampleRate = 16000;
    const bytesPerSample = 2;

    final targetBytes = sampleRate * seconds * bytesPerSample;

    final List<int> pcmBytes = [];

    while (pcmBytes.length < targetBytes) {
      final response = await http.get(Uri.parse(pcmUrl));

      if (response.statusCode == 200) {
        // 👇 ADD THIS LINE HERE
        print("Packet Size: ${response.bodyBytes.length} bytes");

        pcmBytes.addAll(response.bodyBytes);

        // Optional but very useful
        print("Collected: ${pcmBytes.length} / $targetBytes bytes");
      } else {
        print("HTTP Error: ${response.statusCode}");
      }
    }

    if (pcmBytes.length > targetBytes) {
      pcmBytes.removeRange(targetBytes, pcmBytes.length);
    }

    print("Recording Complete");
    print("Final Size: ${pcmBytes.length} bytes");

    return pcmBytes;
  }
}
