import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'sound_fx_web.dart' if (dart.library.io) 'sound_fx_stub.dart';

enum KeySoundType {
  digit,
  operator,
  equals,
  clear,
}

class SoundFx {
  SoundFx._();

  static bool enabled = true;

  static void play(KeySoundType type) {
    if (!enabled) return;

    // 1. استجابة لمسية متدرجة للأندرويد
    switch (type) {
      case KeySoundType.digit:
        HapticFeedback.lightImpact();
        break;
      case KeySoundType.operator:
        HapticFeedback.selectionClick();
        break;
      case KeySoundType.equals:
        HapticFeedback.mediumImpact();
        break;
      case KeySoundType.clear:
        HapticFeedback.lightImpact();
        break;
    }

    // 2. تشغيل الصوت
    if (kIsWeb) {
      playWebSynthTone(type);
    } else {
      SystemSound.play(SystemSoundType.click);
    }
  }

  /// توليد بيانات WAV نقية في الذاكرة لنغمة قصيرة ناعمة بدون ملفات خارجية
  static Uint8List buildToneWav({
    required double frequency,
    required int durationMs,
    double volume = 0.18,
    double? secondFrequency,
  }) {
    const int sampleRate = 22050;
    final int numSamples = (sampleRate * durationMs / 1000).round();
    final int dataSize = numSamples * 2;
    final byteData = ByteData(44 + dataSize);

    void writeAscii(int offset, String text) {
      for (int i = 0; i < text.length; i++) {
        byteData.setUint8(offset + i, text.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    byteData.setUint32(4, 36 + dataSize, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little); // PCM
    byteData.setUint16(22, 1, Endian.little); // Mono
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    byteData.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      final double progress = i / numSamples;
      // غلاف صوتي ناعم (Fade-in سريع + Fade-out سلس لمنع الطقطقة)
      final double envelope =
          math.min(1.0, progress * 18.0) * math.pow(1.0 - progress, 1.8);

      double freq = frequency;
      if (secondFrequency != null && progress > 0.45) {
        freq = secondFrequency;
      }

      final double sampleVal =
          math.sin(2 * math.pi * freq * t) * volume * envelope;
      final int pcm16 = (sampleVal * 32767).round().clamp(-32768, 32767);
      byteData.setInt16(44 + (i * 2), pcm16, Endian.little);
    }

    return byteData.buffer.asUint8List();
  }
}