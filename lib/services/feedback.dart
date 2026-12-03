import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';

/// Bosishga javob: ovoz va vibratsiya. Testlarda soxtasi bilan almashtiriladi.
abstract class TapFeedback {
  void click(SoundType type);
  void done();
  void haptic({required bool strong});
  void preload(SoundType type) {}
}

/// Oldindan yuklangan WAV fayllarni past kechikishli rejimda chaladi.
/// Har tur uchun 5 ta balandlik varianti bor — har bosish biroz boshqacha eshitiladi.
class DeviceFeedback extends TapFeedback {
  static const _variants = 5;
  final _rnd = Random();
  final _rings = <String, Future<_PlayerRing>>{};

  Future<void> init() async {
    // Musiqa/podkastni to'xtatmaydi, telefon ovozsiz rejimda bo'lsa jim turadi (iOS)
    await AudioPlayer.global.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers, respectSilence: true).build(),
    );
  }

  Future<_PlayerRing> _ring(String path) => _rings.putIfAbsent(path, () => _PlayerRing.create(path));

  void _play(String path) => unawaited(_ring(path).then((r) => r.play()).catchError((_) {}));

  @override
  void preload(SoundType type) {
    for (var i = 0; i < _variants; i++) {
      _ring('sounds/${type.name}_$i.wav');
    }
    _ring('sounds/done.wav');
  }

  @override
  void click(SoundType type) => _play('sounds/${type.name}_${_rnd.nextInt(_variants)}.wav');

  @override
  void done() => _play('sounds/done.wav');

  @override
  void haptic({required bool strong}) =>
      unawaited(strong ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact());
}

/// Bitta fayl uchun bir nechta pleer: tez ketma-ket bosilganda ovozlar ustma-ust chalinadi.
class _PlayerRing {
  _PlayerRing(this._players);

  final List<AudioPlayer> _players;
  int _next = 0;

  static Future<_PlayerRing> create(String path, {int size = 3}) async {
    final players = <AudioPlayer>[];
    for (var i = 0; i < size; i++) {
      final p = AudioPlayer();
      await p.setPlayerMode(PlayerMode.lowLatency);
      await p.setReleaseMode(ReleaseMode.stop);
      await p.setSource(AssetSource(path));
      players.add(p);
    }
    return _PlayerRing(players);
  }

  Future<void> play() async {
    final p = _players[_next];
    _next = (_next + 1) % _players.length;
    await p.stop();
    await p.resume();
  }
}
