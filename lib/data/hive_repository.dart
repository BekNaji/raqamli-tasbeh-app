import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'models.dart';
import 'repository.dart';
import 'seed.dart';

/// Barcha ma'lumotlar qurilmada, Hive qutilarida saqlanadi (internet/backend kerak emas).
///
/// Qutilar:
///  - dhikrs:    int kalit (avto) -> zikr map
///  - notebooks: int kalit (avto) -> daftar map
///  - stats:     "dhikrId|YYYY-MM-DD" -> o'sha kungi son
///  - settings:  "app" -> sozlamalar map, "seeded" -> bool
class HiveRepository implements TasbehRepository {
  HiveRepository._(this._dhikrs, this._notebooks, this._stats, this._settings);

  final Box<Map> _dhikrs;
  final Box<Map> _notebooks;
  final Box<int> _stats;
  final Box _settings;

  static Future<HiveRepository> open({bool initFlutter = true}) async {
    if (initFlutter) await Hive.initFlutter();
    final repo = HiveRepository._(
      await Hive.openBox<Map>('dhikrs'),
      await Hive.openBox<Map>('notebooks'),
      await Hive.openBox<int>('stats'),
      await Hive.openBox('settings'),
    );
    await repo._seed();
    return repo;
  }

  Future<void> _seed() async {
    if (_settings.get('seeded') == true) return;
    for (final d in builtinDhikrs) {
      await _dhikrs.add({..._dhikrMap(d), 'builtin': 1, 'is_deleted': 0});
    }
    await _settings.put('seeded', true);
  }

  static Map<String, Object?> _dhikrMap(DhikrDraft d) => {
        'title_uz': d.titleUz.trim(),
        'title_ar': d.titleAr.trim(),
        'title_r': d.titleR.trim(),
        'meaning': d.meaning.trim(),
      };

  static Map<String, Object?> _row(dynamic key, Map value) => {...Map<String, Object?>.from(value), 'id': key as int};

  String get _now => DateTime.now().toIso8601String();

  // ---------- Zikrlar ----------
  @override
  Future<List<Dhikr>> dhikrs() async {
    final list = [for (final k in _dhikrs.keys) Dhikr.fromRow(_row(k, _dhikrs.get(k)!))];
    list.sort((a, b) => a.builtin == b.builtin ? a.id.compareTo(b.id) : (a.builtin ? -1 : 1));
    return list;
  }

  @override
  Future<void> addDhikr(DhikrDraft d) => _dhikrs.add({..._dhikrMap(d), 'builtin': 0, 'is_deleted': 0});

  Future<void> _patchDhikr(int id, Map<String, Object?> patch) async {
    final cur = _dhikrs.get(id);
    if (cur == null || cur['builtin'] == 1) return; // tayyor zikrlar o'zgarmaydi
    await _dhikrs.put(id, {...cur, ...patch});
  }

  @override
  Future<void> updateDhikr(int id, DhikrDraft d) => _patchDhikr(id, _dhikrMap(d));

  @override
  Future<void> deleteDhikr(int id) => _patchDhikr(id, {'is_deleted': 1});

  // ---------- Daftarlar ----------
  @override
  Future<List<Notebook>> notebooks() async => [
        for (final k in _notebooks.keys)
          if (_notebooks.get(k)!['is_deleted'] != 1) Notebook.fromRow(_row(k, _notebooks.get(k)!)),
      ];

  @override
  Future<int> addNotebook(NotebookDraft n) => _notebooks.add({
        'dhikr_id': n.dhikrId,
        'name': n.name.trim(),
        'target': n.target,
        'count': 0,
        'is_deleted': 0,
        'created_at': _now,
        'updated_at': _now,
      });

  Future<void> _patchNotebook(int id, Map<String, Object?> Function(Map cur) patch) async {
    final cur = _notebooks.get(id);
    if (cur == null) return;
    await _notebooks.put(id, {...cur, ...patch(cur), 'updated_at': _now});
  }

  @override
  Future<void> updateNotebook(int id, NotebookDraft n) =>
      _patchNotebook(id, (_) => {'dhikr_id': n.dhikrId, 'name': n.name.trim(), 'target': n.target});

  @override
  Future<void> setNotebookCount(int id, int count) => _patchNotebook(id, (_) => {'count': count});

  @override
  Future<void> deleteNotebook(int id) => _patchNotebook(id, (_) => {'is_deleted': 1});

  // ---------- Bosishlar va statistika ----------
  @override
  Future<void> applyTaps(List<TapBatch> batches) async {
    final stats = <String, int>{};
    for (final t in batches) {
      await _patchNotebook(t.notebookId, (cur) => {'count': (cur['count'] as int) + t.count});
      final key = '${t.dhikrId}|${t.date}';
      stats[key] = (stats[key] ?? _stats.get(key) ?? 0) + t.count;
    }
    await _stats.putAll(stats);
  }

  @override
  Future<List<StatItem>> stats(String? fromDate) async {
    final totals = <int, int>{};
    for (final key in _stats.keys.cast<String>()) {
      final sep = key.indexOf('|');
      final date = key.substring(sep + 1);
      if (fromDate != null && date.compareTo(fromDate) < 0) continue;
      final id = int.parse(key.substring(0, sep));
      totals[id] = (totals[id] ?? 0) + _stats.get(key)!;
    }
    final items = [
      for (final e in totals.entries)
        if (e.value > 0)
          StatItem(dhikrId: e.key, title: (_dhikrs.get(e.key)?['title_uz'] as String?) ?? '—', total: e.value),
    ]..sort((a, b) => b.total.compareTo(a.total));
    return items;
  }

  // ---------- Sozlamalar ----------
  @override
  Future<AppSettings> loadSettings() async {
    final raw = _settings.get('app');
    return raw is Map ? AppSettings.fromJson(Map<String, Object?>.from(raw)) : const AppSettings();
  }

  @override
  Future<void> saveSettings(AppSettings s) => _settings.put('app', s.toJson());
}
