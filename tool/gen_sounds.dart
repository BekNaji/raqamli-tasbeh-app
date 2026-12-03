// Tasbeh ovozlarini sintez qilib, assets/sounds/ ga WAV qilib yozadi.
// Ishga tushirish: dart run tool/gen_sounds.dart
//
// Har bir click turi uchun 5 ta balandlik varianti yaratiladi (±8%),
// ilova har bosishda tasodifiy birini chaladi — ovoz bir xil zerikarli bo'lmaydi.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const sr = 44100;
const variants = [0.92, 0.96, 1.0, 1.04, 1.08];
final rnd = Random(7);

void main() {
  final dir = Directory('assets/sounds')..createSync(recursive: true);
  for (var i = 0; i < variants.length; i++) {
    final j = variants[i];
    _write('${dir.path}/wood_$i.wav', wood(j));
    _write('${dir.path}/drop_$i.wav', drop(j));
    _write('${dir.path}/bowl_$i.wav', bowl(j));
    _write('${dir.path}/glass_$i.wav', glass(j));
  }
  _write('${dir.path}/done.wav', done());
  stdout.writeln('OK: ${dir.path}');
}

Float64List _buf(double seconds) => Float64List((seconds * sr).ceil());

/// Sinus ton: chastota [freq] dan [endFreq] ga eksponensial o'tadi, ovoz balandligi eksponensial so'nadi.
void tone(Float64List out, double freq, double start, double dur, double vol, [double? endFreq]) {
  final f1 = endFreq ?? freq;
  final s0 = (start * sr).round();
  final n = (dur * sr).round();
  var phase = 0.0;
  for (var i = 0; i < n && s0 + i < out.length; i++) {
    final p = i / n;
    final f = freq * pow(f1 / freq, p);
    final env = vol * pow(0.001 / vol, p) * min(1.0, i / (0.002 * sr)); // 2ms attack — "chiq" bo'lmasin
    phase += 2 * pi * f / sr;
    out[s0 + i] += env * sin(phase);
  }
}

/// Yog'och "taq": bandpass shovqin zarbasi + past tana tovushi.
Float64List wood(double j) {
  final out = _buf(0.09);
  final len = (0.04 * sr).round();
  final bp = _Biquad.bandpass(1800 * j, 3);
  final n = (0.05 * sr).round();
  for (var i = 0; i < n; i++) {
    final x = i < len ? (rnd.nextDouble() * 2 - 1) * (1 - i / len) : 0.0;
    out[i] += bp.process(x) * 0.5 * pow(0.002, i / n) * 2.2;
  }
  tone(out, 260 * j, 0, 0.07, 0.22, 120 * j);
  return out;
}

/// Suv tomchisi "blup": balandlik tez ko'tariladi.
Float64List drop(double j) {
  final out = _buf(0.13);
  tone(out, 420 * j, 0, 0.12, 0.24, 950 * j);
  return out;
}

/// Kosa: asosiy ton + nogarmonik obertonlar, sekin so'nadi.
Float64List bowl(double j) {
  final f = 392 * j;
  final out = _buf(1.3);
  tone(out, f, 0, 1.2, 0.16);
  tone(out, f * 2.71, 0, 0.8, 0.06);
  tone(out, f * 5.15, 0, 0.4, 0.025);
  return out;
}

/// Shisha: baland, qisqa, jarangdor "tink".
Float64List glass(double j) {
  final f = 1568 * j;
  final out = _buf(0.4);
  tone(out, f, 0, 0.35, 0.14);
  tone(out, f * 2.4, 0, 0.18, 0.05);
  tone(out, f * 3.9, 0, 0.08, 0.02);
  return out;
}

/// Maqsadga yetganda: ko'tariluvchi uch nota (C5–E5–G5).
Float64List done() {
  final out = _buf(0.7);
  const notes = [523.25, 659.25, 783.99];
  for (var i = 0; i < notes.length; i++) {
    tone(out, notes[i], i * 0.12, 0.4, 0.18);
    tone(out, notes[i] * 2, i * 0.12, 0.2, 0.04);
  }
  return out;
}

void _write(String path, Float64List samples) {
  final data = ByteData(44 + samples.length * 2);
  void str(int o, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(o + i, s.codeUnitAt(i));
    }
  }

  str(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little); // PCM
  data.setUint16(22, 1, Endian.little); // mono
  data.setUint32(24, sr, Endian.little);
  data.setUint32(28, sr * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  str(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final v = (samples[i].clamp(-1.0, 1.0) * 32767).round();
    data.setInt16(44 + i * 2, v, Endian.little);
  }
  File(path).writeAsBytesSync(data.buffer.asUint8List());
}

/// RBJ bandpass filtr (WebAudio BiquadFilter bilan bir xil formula).
class _Biquad {
  final double b0, b1, b2, a1, a2;
  double x1 = 0, x2 = 0, y1 = 0, y2 = 0;

  _Biquad(this.b0, this.b1, this.b2, this.a1, this.a2);

  factory _Biquad.bandpass(double freq, double q) {
    final w = 2 * pi * freq / sr;
    final alpha = sin(w) / (2 * q);
    final a0 = 1 + alpha;
    return _Biquad(alpha / a0, 0, -alpha / a0, -2 * cos(w) / a0, (1 - alpha) / a0);
  }

  double process(double x) {
    final y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2;
    x2 = x1;
    x1 = x;
    y2 = y1;
    y1 = y;
    return y;
  }
}
