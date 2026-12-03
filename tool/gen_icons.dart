// Logo va ilova ikonkalarini (Android, iOS, web) chizib PNG qilib yozadi.
// Ishga tushirish: dart run tool/gen_icons.dart
//
// Dizayn: yashil fon, tasbeh donachalari halqasi, pastda katta oltin donacha va popuk,
// markazda oltin hilol. Har bir shakl "signed distance" bilan chiziladi — chetlari silliq.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

typedef Rgb = (double, double, double);

const bgTop = (0x3A / 255, 0x9A / 255, 0x70 / 255);
const bgBottom = (0x1F / 255, 0x5E / 255, 0x43 / 255);
const cream = (0xF4 / 255, 0xEC / 255, 0xD2 / 255);
const gold = (0xE8 / 255, 0xB9 / 255, 0x4A / 255);

void main() {
  // Android (eski uslubdagi launcher ikonkalari)
  const android = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
  android.forEach((dpi, size) {
    _png('android/app/src/main/res/mipmap-$dpi/ic_launcher.png', render(size, rounded: true));
  });

  // iOS: to'liq kvadrat, shaffoflik bo'lmasligi kerak (App Store talabi)
  final iosDir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
  final iosSizes = <String, int>{};
  for (final f in iosDir.listSync().whereType<File>().where((f) => f.path.endsWith('.png'))) {
    final m = RegExp(r'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png$').firstMatch(f.path);
    if (m != null) iosSizes[f.path] = (double.parse(m[1]!) * int.parse(m[2]!)).round();
  }
  iosSizes.forEach((path, size) => _png(path, render(size, rounded: false), opaque: true));

  // Web
  _png('web/favicon.png', render(32, rounded: true));
  _png('web/icons/Icon-192.png', render(192, rounded: true));
  _png('web/icons/Icon-512.png', render(512, rounded: true));
  _png('web/icons/Icon-maskable-192.png', render(192, rounded: false, scale: 0.8));
  _png('web/icons/Icon-maskable-512.png', render(512, rounded: false, scale: 0.8));

  // Ilova ichidagi logo
  Directory('assets/images').createSync(recursive: true);
  _png('assets/images/logo.png', render(512, rounded: true));

  // Splash (ochilish ekrani): fonsiz belgi, yashil fon ustida markazda turadi
  _png('assets/images/splash.png', render(360, background: false));
  _png('web/splash.png', render(360, background: false));
  const splashDp = 120;
  const androidScale = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};
  androidScale.forEach((dpi, k) {
    _png('android/app/src/main/res/drawable-$dpi/splash.png', render((splashDp * k).round(), background: false));
  });
  const ios = {'LaunchImage.png': 1, 'LaunchImage@2x.png': 2, 'LaunchImage@3x.png': 3};
  ios.forEach((name, k) {
    _png('ios/Runner/Assets.xcassets/LaunchImage.imageset/$name', render(splashDp * k, background: false));
  });

  stdout.writeln('OK: ${android.length + iosSizes.length + 8 + androidScale.length + ios.length} ta rasm');
}

// ---------- Shakllar (birlik koordinatalarda, 0..1, y pastga) ----------

double _circle(double x, double y, double cx, double cy, double r) => sqrt(pow(x - cx, 2) + pow(y - cy, 2)) - r;

double _roundRect(double x, double y, double x0, double y0, double x1, double y1, double r) {
  final cx = (x0 + x1) / 2, cy = (y0 + y1) / 2;
  final hx = (x1 - x0) / 2 - r, hy = (y1 - y0) / 2 - r;
  final dx = (x - cx).abs() - hx, dy = (y - cy).abs() - hy;
  return sqrt(pow(max(dx, 0.0), 2) + pow(max(dy, 0.0), 2)) + min(max(dx, dy), 0.0) - r;
}

const ringCy = 0.44, ringR = 0.27, slots = 21;

/// Rasmni chizadi. [scale] < 1 — maskable ikonkalar uchun mazmunni markazga kichraytiradi.
/// [background] false bo'lsa — faqat belgi, shaffof fonda (splash uchun).
Float64List render(int size, {bool rounded = false, double scale = 1, bool background = true}) {
  final px = Float64List(size * size * 4);
  final beads = [
    for (var i = 1; i < slots; i++)
      (0.5 + ringR * cos(pi / 2 + 2 * pi * i / slots), ringCy + ringR * sin(pi / 2 + 2 * pi * i / slots)),
  ];

  for (var py = 0; py < size; py++) {
    for (var pxI = 0; pxI < size; pxI++) {
      final u = (pxI + 0.5) / size, v = (py + 0.5) / size;
      // Fon: piksel koordinatasida (masshtabsiz)
      final bgD = rounded ? _roundRect(u, v, 0, 0, 1, 1, 0.22) : -1.0;
      var a = background ? _cov(bgD, size, 1) : 0.0;
      if (background && a <= 0) continue;
      Rgb c = background ? _mix(bgTop, bgBottom, v) : cream;
      // Shaffof fonda: rang va alfa qatlamlab yig'iladi ("over" operatori)
      Rgb layer(Rgb base, Rgb top, double l) {
        if (background) return _over(base, top, l);
        final na = a + l * (1 - a);
        if (na <= 0) return base;
        final w = l / na;
        a = na;
        return _mix(base, top, w);
      }

      // Mazmun: masshtablangan koordinatada
      final x = (u - 0.5) / scale + 0.5, y = (v - 0.5) / scale + 0.5;
      var beadD = double.infinity;
      for (final b in beads) {
        beadD = min(beadD, _circle(x, y, b.$1, b.$2, 0.032));
      }
      c = layer(c, cream, _cov(beadD, size, scale));

      // Katta donacha, ip va popuk
      final big = _circle(x, y, 0.5, ringCy + ringR, 0.052);
      final cord = _roundRect(x, y, 0.492, ringCy + ringR, 0.508, 0.82, 0.008);
      final knot = _circle(x, y, 0.5, 0.815, 0.024);
      final tassel = _roundRect(x, y, 0.468, 0.83, 0.532, 0.93, 0.022);
      c = layer(c, gold, _cov(min(min(big, cord), min(knot, tassel)), size, scale));

      // Hilol: katta doiradan siljigan doira ayiriladi
      final moon = max(_circle(x, y, 0.5, ringCy, 0.115), -_circle(x, y, 0.548, ringCy - 0.03, 0.098));
      c = layer(c, gold, _cov(moon, size, scale));

      final o = (py * size + pxI) * 4;
      px[o] = c.$1;
      px[o + 1] = c.$2;
      px[o + 2] = c.$3;
      px[o + 3] = a;
    }
  }
  return px;
}

/// Masofadan qamrov (antialias): chegarada 1 piksel kenglikda silliq o'tish.
double _cov(double d, int size, double scale) => (0.5 - d * size * scale).clamp(0.0, 1.0);

Rgb _mix(Rgb a, Rgb b, double t) => (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t, a.$3 + (b.$3 - a.$3) * t);

Rgb _over(Rgb base, Rgb top, double alpha) => _mix(base, top, alpha);

// ---------- PNG yozish ----------

void _png(String path, Float64List px, {bool opaque = false}) {
  final size = sqrt(px.length ~/ 4).round();
  final ch = opaque ? 3 : 4;
  final raw = BytesBuilder();
  for (var y = 0; y < size; y++) {
    raw.addByte(0); // filtr: yo'q
    for (var x = 0; x < size; x++) {
      final o = (y * size + x) * 4;
      for (var k = 0; k < ch; k++) {
        raw.addByte((px[o + k] * 255).round().clamp(0, 255));
      }
    }
  }
  final ihdr = ByteData(13)
    ..setUint32(0, size)
    ..setUint32(4, size)
    ..setUint8(8, 8)
    ..setUint8(9, opaque ? 2 : 6); // 2 = RGB, 6 = RGBA
  final out = BytesBuilder()..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  _chunk(out, 'IHDR', ihdr.buffer.asUint8List());
  _chunk(out, 'IDAT', ZLibEncoder(level: 9).convert(raw.takeBytes()));
  _chunk(out, 'IEND', const []);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(out.takeBytes());
}

void _chunk(BytesBuilder out, String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  out
    ..add((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List())
    ..add(body)
    ..add((ByteData(4)..setUint32(0, _crc(body))).buffer.asUint8List());
}

final _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}
