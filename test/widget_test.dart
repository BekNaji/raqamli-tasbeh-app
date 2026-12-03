import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:raqamli_tasbeh/data/hive_repository.dart';
import 'package:raqamli_tasbeh/data/models.dart';
import 'package:raqamli_tasbeh/services/feedback.dart';
import 'package:raqamli_tasbeh/state/app_controller.dart';
import 'package:raqamli_tasbeh/state/progress.dart';

class FakeFeedback extends TapFeedback {
  final events = <String>[];

  @override
  void click(SoundType type) => events.add('click:${type.name}');

  @override
  void done() => events.add('done');

  @override
  void haptic({required bool strong}) => events.add(strong ? 'haptic:strong' : 'haptic:light');
}

void main() {
  late Directory dir;
  late HiveRepository repo;
  late FakeFeedback fb;
  var now = DateTime(2026, 12, 3, 10);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('tasbeh_test');
    Hive.init(dir.path);
    repo = await HiveRepository.open(initFlutter: false);
    fb = FakeFeedback();
    now = DateTime(2026, 12, 3, 10);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  AppController controller({int flushEvery = 10}) =>
      AppController(repo, fb, clock: () => now, flushEvery: flushEvery, flushDelay: const Duration(hours: 1));

  test('tayyor zikrlar bir marta qo\'shiladi', () async {
    expect((await repo.dhikrs()).length, 7);
    await Hive.close();
    Hive.init(dir.path);
    repo = await HiveRepository.open(initFlutter: false);
    expect((await repo.dhikrs()).length, 7);
    expect((await repo.dhikrs()).every((d) => d.builtin), isTrue);
  });

  test('progressOf: maqsadda to\'liq halqa, keyin yangi aylana', () {
    const n = Notebook(id: 1, dhikrId: 1, name: 'x', target: 33);
    expect(progressOf(n).current, 0);
    expect(progressOf(n.copyWith(count: 33)), (current: 33, laps: 1, fraction: 1.0));
    expect(progressOf(n.copyWith(count: 34)).current, 1);
  });

  test('bosish: sanoq, ovoz/vibratsiya va maqsadga yetish', () async {
    final app = controller();
    await app.init();
    final dhikrId = app.dhikrs.first.id;
    await app.createNotebook(NotebookDraft(dhikrId: dhikrId, name: 'Test', target: 3));

    for (var i = 0; i < 3; i++) {
      app.tap();
    }
    expect(app.activeNotebook!.count, 3);
    expect(fb.events, ['click:wood', 'haptic:light', 'click:wood', 'haptic:light', 'done', 'haptic:strong']);

    await app.flush();
    final saved = (await repo.notebooks()).single;
    expect(saved.count, 3);
  });

  test('flushEvery bosishda avtomatik saqlaydi va statistika kunlar bo\'yicha', () async {
    final app = controller(flushEvery: 2);
    await app.init();
    final a = app.dhikrs[0].id;
    final b = app.dhikrs[1].id;
    await app.createNotebook(NotebookDraft(dhikrId: a, name: 'A', target: 33));
    app.tap();
    app.tap(); // 2-bosishda o'zi saqlaydi
    await app.flush();
    expect((await repo.notebooks()).single.count, 2);

    now = now.subtract(const Duration(days: 10));
    await app.createNotebook(NotebookDraft(dhikrId: b, name: 'B', target: 33));
    app.tap();

    now = DateTime(2026, 12, 3, 10);
    final daily = await app.stats(StatPeriod.daily);
    expect(daily.map((s) => (s.dhikrId, s.total)), [(a, 2)]);
    final all = await app.stats(StatPeriod.all);
    expect(all.map((s) => (s.dhikrId, s.total)), [(a, 2), (b, 1)]);
  });

  test('ishlatilayotgan zikr o\'chmaydi; o\'chirilgani statistikada qoladi', () async {
    final app = controller();
    await app.init();
    await app.createDhikr(const DhikrDraft(titleUz: 'Mening zikrim'));
    final mine = app.dhikrs.last;
    expect(mine.builtin, isFalse);
    await app.createNotebook(NotebookDraft(dhikrId: mine.id, name: 'M', target: 10));
    app.tap();
    expect(await app.removeDhikr(mine.id), isFalse);

    await app.removeNotebook(app.activeNotebook!.id);
    expect(app.activeNotebook, isNull);
    expect(await app.removeDhikr(mine.id), isTrue);
    expect(app.dhikrs.any((d) => d.id == mine.id), isFalse);
    expect((await app.stats(StatPeriod.all)).single.title, 'Mening zikrim');
  });

  test('sozlamalar saqlanadi', () async {
    final app = controller();
    await app.init();
    await app.setSoundType(SoundType.bowl);
    expect(app.settings.language, isNull); // birinchi ishga tushirishda til so'raladi
    await app.updateSettings((s) => s.copyWith(haptic: false, theme: ThemeChoice.dark, language: AppLang.ru));
    final loaded = await repo.loadSettings();
    expect(loaded.soundType, SoundType.bowl);
    expect(loaded.haptic, isFalse);
    expect(loaded.theme, ThemeChoice.dark);
    expect(loaded.language, AppLang.ru);
  });
}
