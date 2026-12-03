/// Zikr turi. `builtin` — ilova bilan keladigan tayyor zikr (tahrirlab/o'chirib bo'lmaydi).
class Dhikr {
  const Dhikr({
    required this.id,
    required this.titleUz,
    this.titleAr = '',
    this.titleR = '',
    this.meaning = '',
    this.builtin = false,
    this.deleted = false,
  });

  final int id;
  final String titleUz;
  final String titleAr; // arabcha yozilishi
  final String titleR; // lotincha o'qilishi
  final String meaning;
  final bool builtin;
  final bool deleted; // yumshoq o'chirish: statistika saqlanadi

  factory Dhikr.fromRow(Map<String, Object?> r) => Dhikr(
    id: r['id'] as int,
    titleUz: r['title_uz'] as String,
    titleAr: r['title_ar'] as String? ?? '',
    titleR: r['title_r'] as String? ?? '',
    meaning: r['meaning'] as String? ?? '',
    builtin: (r['builtin'] as int? ?? 0) == 1,
    deleted: (r['is_deleted'] as int? ?? 0) == 1,
  );

  Dhikr copyWith({String? titleUz, String? titleAr, String? titleR, String? meaning, bool? deleted}) => Dhikr(
    id: id,
    titleUz: titleUz ?? this.titleUz,
    titleAr: titleAr ?? this.titleAr,
    titleR: titleR ?? this.titleR,
    meaning: meaning ?? this.meaning,
    builtin: builtin,
    deleted: deleted ?? this.deleted,
  );
}

/// Formadan keladigan zikr ma'lumoti (id hali yo'q).
class DhikrDraft {
  const DhikrDraft({required this.titleUz, this.titleAr = '', this.titleR = '', this.meaning = ''});

  final String titleUz;
  final String titleAr;
  final String titleR;
  final String meaning;
}

/// Daftar: tanlangan zikr bo'yicha maqsadli hisoblagich.
class Notebook {
  const Notebook({required this.id, required this.dhikrId, required this.name, required this.target, this.count = 0});

  final int id;
  final int dhikrId;
  final String name;
  final int target;
  final int count;

  factory Notebook.fromRow(Map<String, Object?> r) => Notebook(
    id: r['id'] as int,
    dhikrId: r['dhikr_id'] as int,
    name: r['name'] as String,
    target: r['target'] as int,
    count: r['count'] as int,
  );

  Notebook copyWith({int? dhikrId, String? name, int? target, int? count}) => Notebook(
    id: id,
    dhikrId: dhikrId ?? this.dhikrId,
    name: name ?? this.name,
    target: target ?? this.target,
    count: count ?? this.count,
  );
}

class NotebookDraft {
  const NotebookDraft({required this.dhikrId, required this.name, required this.target});

  final int dhikrId;
  final String name;
  final int target;
}

enum SoundType {
  wood("Yog'och"),
  drop('Tomchi'),
  bowl('Kosa'),
  glass('Shisha');

  const SoundType(this.label);
  final String label;

  static SoundType parse(Object? v) => values.firstWhere((t) => t.name == v, orElse: () => wood);
}

/// Ilova tili. [code] — Material vidjetlari uchun locale.
enum AppLang {
  uz("O'zbekcha", 'uz'),
  uzCyrl('Ўзбекча', 'uz'),
  ru('Русский', 'ru'),
  en('English', 'en');

  const AppLang(this.label, this.code);
  final String label; // tilning o'z nomi
  final String code;

  static AppLang? parse(Object? v) {
    for (final l in values) {
      if (l.name == v) return l;
    }
    return null;
  }
}

/// Ilova mavzusi: tizimga ergashadi yoki doim yorug' / qorong'i.
enum ThemeChoice {
  system('Tizim'),
  light("Yorug'"),
  dark("Qorong'i");

  const ThemeChoice(this.label);
  final String label;

  static ThemeChoice parse(Object? v) => values.firstWhere((t) => t.name == v, orElse: () => system);
}

class AppSettings {
  const AppSettings({
    this.reading = true,
    this.sound = true,
    this.haptic = true,
    this.soundType = SoundType.wood,
    this.theme = ThemeChoice.system,
    this.language,
    this.activeNotebookId,
  });

  final bool reading; // lotincha o'qilishini ko'rsatish
  final bool sound;
  final bool haptic;
  final SoundType soundType;
  final ThemeChoice theme;
  final AppLang? language; // null — hali tanlanmagan (birinchi ishga tushirish)
  final int? activeNotebookId;

  AppSettings copyWith({
    bool? reading,
    bool? sound,
    bool? haptic,
    SoundType? soundType,
    ThemeChoice? theme,
    AppLang? language,
    int? Function()? activeNotebookId, // null ni ham berish uchun funksiya
  }) => AppSettings(
    reading: reading ?? this.reading,
    sound: sound ?? this.sound,
    haptic: haptic ?? this.haptic,
    soundType: soundType ?? this.soundType,
    theme: theme ?? this.theme,
    language: language ?? this.language,
    activeNotebookId: activeNotebookId != null ? activeNotebookId() : this.activeNotebookId,
  );

  Map<String, Object?> toJson() => {
    'reading': reading,
    'sound': sound,
    'haptic': haptic,
    'sound_type': soundType.name,
    'theme': theme.name,
    'language': language?.name,
    'active_notebook_id': activeNotebookId,
  };

  factory AppSettings.fromJson(Map<String, Object?> j) => AppSettings(
    reading: j['reading'] as bool? ?? true,
    sound: j['sound'] as bool? ?? true,
    haptic: j['haptic'] as bool? ?? true,
    soundType: SoundType.parse(j['sound_type']),
    theme: ThemeChoice.parse(j['theme']),
    language: AppLang.parse(j['language']),
    activeNotebookId: j['active_notebook_id'] as int?,
  );
}

/// Bir nechta bosishni bazaga yozish uchun: qaysi daftar, qaysi zikr, qaysi kun.
class TapBatch {
  const TapBatch({required this.notebookId, required this.dhikrId, required this.date, required this.count});

  final int notebookId;
  final int dhikrId;
  final String date; // YYYY-MM-DD (mahalliy vaqt)
  final int count;
}

enum StatPeriod {
  daily('Kunlik', 1),
  weekly('Haftalik', 7),
  monthly('Oylik', 30),
  all('Umumiy', null);

  const StatPeriod(this.label, this.days);
  final String label;
  final int? days; // null — barcha vaqt
}

class StatItem {
  const StatItem({required this.dhikrId, required this.title, required this.total});

  final int dhikrId;
  final String title;
  final int total;
}

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
