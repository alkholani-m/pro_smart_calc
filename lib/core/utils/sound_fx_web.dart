// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:convert';
import 'dart:html' as html;
import 'sound_fx.dart';

final Map<KeySoundType, String> _cachedDataUrls = {};

void playWebSynthTone(KeySoundType type) {
  try {
    final url = _cachedDataUrls.putIfAbsent(type, () {
      late final List<int> wav;
      switch (type) {
        case KeySoundType.digit:
          wav = SoundFx.buildToneWav(frequency: 620, durationMs: 42, volume: 0.16);
          break;
        case KeySoundType.operator:
          wav = SoundFx.buildToneWav(frequency: 780, durationMs: 50, volume: 0.18);
          break;
        case KeySoundType.equals:
          wav = SoundFx.buildToneWav(
            frequency: 660,
            secondFrequency: 990,
            durationMs: 110,
            volume: 0.22,
          );
          break;
        case KeySoundType.clear:
          wav = SoundFx.buildToneWav(frequency: 360, durationMs: 65, volume: 0.18);
          break;
      }
      return 'data:audio/wav;base64,${base64Encode(wav)}';
    });

    final audio = html.AudioElement(url);
    audio.play();
  } catch (_) {}
}