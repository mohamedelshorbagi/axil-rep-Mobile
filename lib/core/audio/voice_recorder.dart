import 'dart:io' show File, Directory;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:record/record.dart';

import '../sync/client_id.dart';

/// A finished voice note, held in memory until the visit is saved.
class VoiceClip {
  const VoiceClip({
    required this.bytes,
    required this.duration,
    this.mime = 'audio/mp4',
  });

  final List<int> bytes;
  final Duration duration;
  final String mime;
}

/// Records visit voice notes. Transcription is V2; only the audio is kept.
abstract class VoiceRecorder {
  /// Asks for the microphone just in time; false when the rep refuses.
  Future<bool> start();

  /// Stops and returns the note; null when nothing was recorded.
  Future<VoiceClip?> stop();

  /// Stops and throws the recording away.
  Future<void> cancel();

  Future<void> dispose();
}

/// Real microphone through the record package. AAC at 32 kbit/s mono:
/// about 240 KB a minute, small enough to send through the sync queue.
class RecordVoiceRecorder implements VoiceRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  DateTime? _startedAt;

  static const _config = RecordConfig(
    bitRate: 32000,
    sampleRate: 16000,
    numChannels: 1,
  );

  @override
  Future<bool> start() async {
    if (!await _recorder.hasPermission()) return false;
    // On the web the recording stays in a blob; elsewhere a temp file that
    // is read back and deleted in stop().
    final path = kIsWeb
        ? ''
        : '${Directory.systemTemp.path}/voice-${newClientId()}.m4a';
    await _recorder.start(_config, path: path);
    _startedAt = DateTime.now();
    return true;
  }

  @override
  Future<VoiceClip?> stop() async {
    final startedAt = _startedAt;
    _startedAt = null;
    final path = await _recorder.stop();
    if (path == null || startedAt == null) return null;
    final duration = DateTime.now().difference(startedAt);
    final List<int> bytes;
    if (kIsWeb) {
      bytes = (await http.get(Uri.parse(path))).bodyBytes;
    } else {
      final file = File(path);
      bytes = await file.readAsBytes();
      await file.delete();
    }
    return bytes.isEmpty ? null : VoiceClip(bytes: bytes, duration: duration);
  }

  @override
  Future<void> cancel() async {
    _startedAt = null;
    await _recorder.cancel();
  }

  @override
  Future<void> dispose() => _recorder.dispose();
}
