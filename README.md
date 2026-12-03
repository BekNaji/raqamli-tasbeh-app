# Raqamli Tasbeh

Oflayn zikr hisoblagich (Android / iOS). Backend yo'q — barcha ma'lumotlar qurilmada **Hive** bilan saqlanadi.

## Imkoniyatlar

- **Tasbeh** — katta bosiladigan maydon, progress halqasi, aylanalar soni, nolga tushirish
- **Daftarlar** — har biri o'z zikri va maqsadi (33 / 99 / 100 / 1000 yoki ixtiyoriy) bilan
- **Zikrlar** — 7 ta tayyor zikr (arabcha, lotincha o'qilishi, ma'nosi) + o'zingizniki
- **Statistika** — kunlik / haftalik / oylik / umumiy
- **Sozlamalar** — lotincha o'qilishi, ovoz, vibratsiya, ovoz turi (yog'och, tomchi, kosa, shisha)

## Tuzilishi

```
lib/
  data/       modellar, TasbehRepository interfeysi, HiveRepository, tayyor zikrlar
  services/   ovoz (audioplayers, low-latency) va vibratsiya
  state/      AppController (provider/ChangeNotifier), progress hisoblash
  ui/         ekranlar va formalar
tool/gen_sounds.dart   assets/sounds/*.wav ni sintez qiladi
```

Bosishlar avval xotirada yig'iladi va har 10 bosishda, 3 soniya to'xtagandan keyin
yoki ilova fonga o'tganda Hive'ga yoziladi — tez bosishda ham qotmaydi va hech biri yo'qolmaydi.

## Ishga tushirish

```bash
flutter pub get
flutter run
```

Testlar va tahlil:

```bash
flutter test
flutter analyze
```

Ovozlarni qayta generatsiya qilish (parametrlarni `tool/gen_sounds.dart` da o'zgartirib):

```bash
dart run tool/gen_sounds.dart
```
