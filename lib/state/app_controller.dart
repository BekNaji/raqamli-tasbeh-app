import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../services/feedback.dart';

class AppController extends ChangeNotifier {
  AppController(
    this._repo,
    this._feedback, {
    DateTime Function()? clock,
    this.flushEvery = 10,
    this.flushDelay = const Duration(seconds: 3),
  }) : _clock = clock ?? DateTime.now;

  final TasbehRepository _repo;
  final TapFeedback _feedback;
  final DateTime Function() _clock;

  /// Har N bosishda yoki to'xtagandan [flushDelay] keyin bazaga yoziladi.
  final int flushEvery;
  final Duration flushDelay;

  bool ready = false;
  String? error;
  AppSettings settings = const AppSettings();
  List<Dhikr> _allDhikrs = [];
  List<Notebook> notebooks = [];

  final _pending = <(int notebookId, int dhikrId, String date), int>{};
  int _sinceFlush = 0;
  Timer? _timer;
  Future<void> _flushChain = Future.value();

  /// Ko'rinadigan (o'chirilmagan) zikrlar.
  List<Dhikr> get dhikrs => _allDhikrs.where((d) => !d.deleted).toList();

  Dhikr? dhikrById(int id) {
    for (final d in _allDhikrs) {
      if (d.id == id) return d;
    }
    return null;
  }

  Notebook? get activeNotebook {
    for (final n in notebooks) {
      if (n.id == settings.activeNotebookId) return n;
    }
    return notebooks.isEmpty ? null : notebooks.first;
  }

  int usedCount(int dhikrId) => notebooks.where((n) => n.dhikrId == dhikrId).length;

  Future<void> init() async {
    try {
      final results = await Future.wait([_repo.dhikrs(), _repo.notebooks(), _repo.loadSettings()]);
      _allDhikrs = results[0] as List<Dhikr>;
      notebooks = results[1] as List<Notebook>;
      settings = results[2] as AppSettings;
      _feedback.preload(settings.soundType);
      ready = true;
    } catch (e) {
      error = "Ma'lumotlarni o'qib bo'lmadi: $e";
    }
    notifyListeners();
  }

  // ---------- Tasbeh ----------
  void tap() {
    final nb = activeNotebook;
    if (nb == null) return;
    final updated = nb.copyWith(count: nb.count + 1);
    notebooks = [for (final n in notebooks) n.id == nb.id ? updated : n];

    final key = (nb.id, nb.dhikrId, dateKey(_clock()));
    _pending[key] = (_pending[key] ?? 0) + 1;

    final reached = updated.count % updated.target == 0;
    if (settings.sound) reached ? _feedback.done() : _feedback.click(settings.soundType);
    if (settings.haptic) _feedback.haptic(strong: reached);
    notifyListeners();

    _timer?.cancel();
    if (++_sinceFlush >= flushEvery) {
      flush();
    } else {
      _timer = Timer(flushDelay, flush);
    }
  }

  bool get hasPending => _pending.isNotEmpty;

  /// Yig'ilgan bosishlarni bazaga yozadi. Ketma-ket chaqiruvlar navbat bilan bajariladi;
  /// xato bo'lsa bosishlar yo'qolmaydi — keyingi safar qayta yoziladi.
  Future<void> flush() {
    _timer?.cancel();
    _sinceFlush = 0;
    if (_pending.isEmpty) return _flushChain;
    final snapshot = Map.of(_pending);
    _pending.clear();
    final batches = [
      for (final e in snapshot.entries)
        TapBatch(notebookId: e.key.$1, dhikrId: e.key.$2, date: e.key.$3, count: e.value),
    ];
    return _flushChain = _flushChain.then((_) async {
      try {
        await _repo.applyTaps(batches);
      } catch (e) {
        snapshot.forEach((k, v) => _pending[k] = (_pending[k] ?? 0) + v);
        debugPrint('flush xatosi: $e');
      }
    });
  }

  Future<void> resetNotebook(int id) async {
    await flush();
    notebooks = [for (final n in notebooks) n.id == id ? n.copyWith(count: 0) : n];
    notifyListeners();
    await _repo.setNotebookCount(id, 0);
  }

  // ---------- Daftarlar ----------
  Future<void> setActive(int? id) async {
    settings = settings.copyWith(activeNotebookId: () => id);
    notifyListeners();
    await _repo.saveSettings(settings);
  }

  Future<void> createNotebook(NotebookDraft d) async {
    await flush();
    final id = await _repo.addNotebook(d);
    notebooks = await _repo.notebooks();
    await setActive(id);
  }

  Future<void> updateNotebook(int id, NotebookDraft d) async {
    await flush();
    await _repo.updateNotebook(id, d);
    notebooks = await _repo.notebooks();
    notifyListeners();
  }

  Future<void> removeNotebook(int id) async {
    await flush();
    await _repo.deleteNotebook(id);
    notebooks = await _repo.notebooks();
    if (settings.activeNotebookId == id) {
      await setActive(notebooks.isEmpty ? null : notebooks.first.id);
    } else {
      notifyListeners();
    }
  }

  // ---------- Zikrlar ----------
  Future<void> createDhikr(DhikrDraft d) async {
    await _repo.addDhikr(d);
    await _reloadDhikrs();
  }

  Future<void> updateDhikr(int id, DhikrDraft d) async {
    await _repo.updateDhikr(id, d);
    await _reloadDhikrs();
  }

  /// Daftarda ishlatilayotgan zikrni o'chirib bo'lmaydi — false qaytadi.
  Future<bool> removeDhikr(int id) async {
    if (usedCount(id) > 0) return false;
    await _repo.deleteDhikr(id);
    await _reloadDhikrs();
    return true;
  }

  Future<void> _reloadDhikrs() async {
    _allDhikrs = await _repo.dhikrs();
    notifyListeners();
  }

  // ---------- Statistika ----------
  Future<List<StatItem>> stats(StatPeriod period) async {
    await flush();
    final days = period.days;
    final from = days == null ? null : dateKey(_clock().subtract(Duration(days: days - 1)));
    return _repo.stats(from);
  }

  // ---------- Sozlamalar ----------
  Future<void> setSoundType(SoundType type) async {
    settings = settings.copyWith(soundType: type);
    _feedback.preload(type);
    _feedback.click(type); // namunasi darhol eshitilsin
    notifyListeners();
    await _repo.saveSettings(settings);
  }

  Future<void> updateSettings(AppSettings Function(AppSettings s) change) async {
    settings = change(settings);
    notifyListeners();
    await _repo.saveSettings(settings);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
