import 'package:material_ui/material_ui.dart';

import '../data/models.dart';

/// Ilova matnlari 4 tilda. Har bir matn bir joyda: uz (lotin), uz (kirill), ru, en.
/// Ishlatish: `final s = S.of(context);` → `s.save`.
class S {
  const S(this.lang);

  final AppLang lang;

  static S of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_SScope>()?.s ?? const S(AppLang.uz);

  /// Ilova daraxtiga joriy tilni beradi; til o'zgarsa unga bog'liq vidjetlar qayta chiziladi.
  static Widget scope({required AppLang lang, required Widget child}) => _SScope(s: S(lang), child: child);

  String _t(String uz, String cyr, String ru, String en) => switch (lang) {
    AppLang.uz => uz,
    AppLang.uzCyrl => cyr,
    AppLang.ru => ru,
    AppLang.en => en,
  };

  // ---------- Umumiy ----------
  String get appName => _t('Raqamli Tasbeh', 'Рақамли Тасбеҳ', 'Цифровые чётки', 'Digital Tasbeeh');
  String get save => _t('Saqlash', 'Сақлаш', 'Сохранить', 'Save');
  String get cancel => _t('Bekor qilish', 'Бекор қилиш', 'Отмена', 'Cancel');
  String get yes => _t('Ha', 'Ҳа', 'Да', 'Yes');
  String get edit => _t('Tahrirlash', 'Таҳрирлаш', 'Изменить', 'Edit');
  String get delete => _t("O'chirish", 'Ўчириш', 'Удалить', 'Delete');
  String get name => _t('Nomi', 'Номи', 'Название', 'Name');

  // ---------- Navigatsiya ----------
  String get tabTasbeh => _t('Tasbeh', 'Тасбеҳ', 'Чётки', 'Tasbeeh');
  String get tabNotebooks => _t('Daftarlar', 'Дафтарлар', 'Списки', 'Lists');
  String get tabStats => _t('Statistika', 'Статистика', 'Статистика', 'Statistics');
  String get tabSettings => _t('Sozlamalar', 'Созламалар', 'Настройки', 'Settings');

  // ---------- Tasbeh ekrani ----------
  String get countAction => _t('Sanash', 'Санаш', 'Счёт', 'Count');
  String laps(int n) => _t('Aylana: $n', 'Айлана: $n', 'Кругов: $n', 'Rounds: $n');
  String total(int n) => _t('Jami: $n', 'Жами: $n', 'Всего: $n', 'Total: $n');
  String get reset => _t('Nolga tushirish', 'Нолга тушириш', 'Сбросить', 'Reset');
  String resetConfirm(String name) => _t(
    '"$name" sanog\'i nolga tushirilsinmi?',
    '"$name" саноғи нолга туширилсинми?',
    'Сбросить счёт «$name»?',
    'Reset the count of "$name"?',
  );
  String get chooseNotebook => _t('Daftarni tanlang', 'Дафтарни танланг', 'Выберите список', 'Choose a list');
  String target(int n) => _t('Maqsad: $n', 'Мақсад: $n', 'Цель: $n', 'Goal: $n');
  String get newNotebook => _t('Yangi daftar', 'Янги дафтар', 'Новый список', 'New list');
  String get noNotebookTitle => _t("Hali daftar yo'q", 'Ҳали дафтар йўқ', 'Списков пока нет', 'No lists yet');
  String get noNotebookHint => _t(
    'Zikr va maqsadni tanlab, birinchi daftaringizni yarating',
    'Зикр ва мақсадни танлаб, биринчи дафтарингизни яратинг',
    'Выберите зикр и цель, чтобы создать первый список',
    'Pick a dhikr and a goal to create your first list',
  );
  String get createNotebook => _t('Daftar yaratish', 'Дафтар яратиш', 'Создать список', 'Create list');

  // ---------- Daftarlar ----------
  String get editNotebook => _t('Daftarni tahrirlash', 'Дафтарни таҳрирлаш', 'Изменить список', 'Edit list');
  String get notebooksEmpty => _t(
    "Daftar yo'q. + tugmasi bilan yarating",
    'Дафтар йўқ. + тугмаси билан яратинг',
    'Списков нет. Создайте кнопкой +',
    'No lists. Create one with the + button',
  );
  String deleteNotebookConfirm(String name) => _t(
    '"$name" daftari o\'chirilsinmi?',
    '"$name" дафтари ўчирилсинми?',
    'Удалить список «$name»?',
    'Delete the list "$name"?',
  );
  String get nameHint => _t(
    "Bo'sh qolsa — zikr nomi",
    'Бўш қолса — зикр номи',
    'Если пусто — название зикра',
    'If empty — the dhikr name',
  );
  String get dhikr => _t('Zikr', 'Зикр', 'Зикр', 'Dhikr');
  String get targetCount => _t('Maqsad (soni)', 'Мақсад (сони)', 'Цель (количество)', 'Goal (count)');

  // ---------- Statistika ----------
  String period(StatPeriod p) => switch (p) {
    StatPeriod.daily => _t('Kunlik', 'Кунлик', 'День', 'Day'),
    StatPeriod.weekly => _t('Haftalik', 'Ҳафталик', 'Неделя', 'Week'),
    StatPeriod.monthly => _t('Oylik', 'Ойлик', 'Месяц', 'Month'),
    StatPeriod.all => _t('Umumiy', 'Умумий', 'Всё время', 'All time'),
  };
  String get statsEmpty =>
      _t("Bu davrda zikr yo'q", 'Бу даврда зикр йўқ', 'За этот период зикров нет', 'No dhikr in this period');
  String get totalLabel => _t('Jami', 'Жами', 'Всего', 'Total');

  // ---------- Sozlamalar ----------
  String get theme => _t('Mavzu', 'Мавзу', 'Тема', 'Theme');
  String themeName(ThemeChoice t) => switch (t) {
    ThemeChoice.system => _t('Tizim', 'Тизим', 'Система', 'System'),
    ThemeChoice.light => _t("Yorug'", 'Ёруғ', 'Светлая', 'Light'),
    ThemeChoice.dark => _t("Qorong'i", 'Қоронғи', 'Тёмная', 'Dark'),
  };
  String get language => _t('Til', 'Тил', 'Язык', 'Language');
  String get appearance =>
      _t("Ko'rinish va effektlar", 'Кўриниш ва эффектлар', 'Вид и эффекты', 'Appearance and effects');
  String get transliteration => _t("Lotincha o'qilishi", 'Лотинча ўқилиши', 'Транслитерация', 'Transliteration');
  String get sound => _t('Ovoz', 'Овоз', 'Звук', 'Sound');
  String get vibration => _t('Vibratsiya', 'Вибрация', 'Вибрация', 'Vibration');
  String get soundTypeLabel => _t(
    'Ovoz turi (bosib eshiting)',
    'Овоз тури (босиб эшитинг)',
    'Тип звука (нажмите, чтобы прослушать)',
    'Sound type (tap to preview)',
  );
  String soundName(SoundType t) => switch (t) {
    SoundType.wood => _t("Yog'och", 'Ёғоч', 'Дерево', 'Wood'),
    SoundType.drop => _t('Tomchi', 'Томчи', 'Капля', 'Drop'),
    SoundType.bowl => _t('Kosa', 'Коса', 'Чаша', 'Bowl'),
    SoundType.glass => _t('Shisha', 'Шиша', 'Стекло', 'Glass'),
  };
  String get dhikrs => _t('Zikrlar', 'Зикрлар', 'Зикры', 'Dhikrs');
  String get dhikrList => _t("Zikrlar ro'yxati", 'Зикрлар рўйхати', 'Список зикров', 'Dhikr list');
  String dhikrCount(int n) => _t('$n ta zikr', '$n та зикр', 'Зикров: $n', '$n dhikrs');
  String get localOnly => _t(
    "Ma'lumotlar faqat shu qurilmada saqlanadi",
    'Маълумотлар фақат шу қурилмада сақланади',
    'Данные хранятся только на этом устройстве',
    'Data is stored only on this device',
  );

  // ---------- Zikrlar ----------
  String get newDhikr => _t('Yangi zikr', 'Янги зикр', 'Новый зикр', 'New dhikr');
  String get editDhikr => _t('Zikrni tahrirlash', 'Зикрни таҳрирлаш', 'Изменить зикр', 'Edit dhikr');
  String get builtinDhikr => _t('Tayyor zikr', 'Тайёр зикр', 'Встроенный зикр', 'Built-in dhikr');
  String get arabicSpelling => _t('Arabcha yozilishi', 'Арабча ёзилиши', 'Написание на арабском', 'Arabic spelling');
  String get meaning => _t("Ma'nosi", 'Маъноси', 'Значение', 'Meaning');
  String dhikrInUse(int n) => _t(
    "Bu zikr $n ta daftarda ishlatilmoqda. Avval daftarlarni o'chiring yoki o'zgartiring.",
    'Бу зикр $n та дафтарда ишлатилмоқда. Аввал дафтарларни ўчиринг ёки ўзгартиринг.',
    'Этот зикр используется в списках: $n. Сначала удалите или измените их.',
    'This dhikr is used in $n list(s). Delete or change them first.',
  );
  String deleteDhikrConfirm(String name) => _t(
    '"$name" zikri o\'chirilsinmi? Statistikadagi eski sanoqlar saqlanib qoladi.',
    '"$name" зикри ўчирилсинми? Статистикадаги эски саноқлар сақланиб қолади.',
    'Удалить зикр «$name»? Прежние счёты в статистике сохранятся.',
    'Delete the dhikr "$name"? Past counts stay in the statistics.',
  );

  /// Tayyor zikr nomi joriy tilda; foydalanuvchi zikrlari o'zgarmaydi.
  String dhikrName(Dhikr d) => d.builtin ? (_builtin[d.titleUz]?.name(this) ?? d.titleUz) : d.titleUz;

  String dhikrMeaning(Dhikr d) => d.builtin ? (_builtin[d.titleUz]?.meaning(this) ?? d.meaning) : d.meaning;
}

class _SScope extends InheritedWidget {
  const _SScope({required this.s, required super.child});

  final S s;

  @override
  bool updateShouldNotify(_SScope old) => old.s.lang != s.lang;
}

/// Tayyor zikrlar tarjimasi — kalit: seed.dart dagi titleUz (o'zgarmas).
class _BuiltinText {
  const _BuiltinText(this._name, this._meaning);

  final List<String> _name; // uz, cyr, ru, en
  final List<String> _meaning;

  String name(S s) => s._t(_name[0], _name[1], _name[2], _name[3]);
  String meaning(S s) => s._t(_meaning[0], _meaning[1], _meaning[2], _meaning[3]);
}

const _builtin = <String, _BuiltinText>{
  'Subhanallah': _BuiltinText(
    ['Subhanallah', 'Субҳаналлоҳ', 'Субханаллах', 'Subhanallah'],
    ["Allohni pok deb ulug'layman", 'Аллоҳни пок деб улуғлайман', 'Пречист Аллах', 'Glory be to Allah'],
  ),
  'Alhamdulillah': _BuiltinText(
    ['Alhamdulillah', 'Алҳамдулиллаҳ', 'Альхамдулиллях', 'Alhamdulillah'],
    ['Alloh uchun hamd', 'Аллоҳ учун ҳамд', 'Хвала Аллаху', 'All praise is due to Allah'],
  ),
  'Allahu Akbar': _BuiltinText(
    ['Allahu Akbar', 'Аллоҳу Акбар', 'Аллаху Акбар', 'Allahu Akbar'],
    ['Alloh buyukdir', 'Аллоҳ буюкдир', 'Аллах велик', 'Allah is the Greatest'],
  ),
  'La ilaha illallah': _BuiltinText(
    ['La ilaha illallah', 'Ла илаҳа иллаллоҳ', 'Ля иляха илляЛлах', 'La ilaha illallah'],
    ["Allohdan o'zga iloh yo'q", 'Аллоҳдан ўзга илоҳ йўқ', 'Нет божества, кроме Аллаха', 'There is no god but Allah'],
  ),
  'La hawla wa la quwwata illa billah': _BuiltinText(
    [
      'La hawla wa la quwwata illa billah',
      'Ла ҳавла ва ла қуввата илла биллаҳ',
      'Ля хауля ва ля куввата илля биллях',
      'La hawla wa la quwwata illa billah',
    ],
    [
      'Kuch va qudrat faqat Allohdadir',
      'Куч ва қудрат фақат Аллоҳдадир',
      'Нет силы и мощи, кроме как у Аллаха',
      'There is no power nor strength except with Allah',
    ],
  ),
  "Astag'firullah": _BuiltinText(
    ["Astag'firullah", 'Астағфируллоҳ', 'Астагфируллах', 'Astaghfirullah'],
    [
      "Allohdan mag'firat so'rayman",
      'Аллоҳдан мағфират сўрайман',
      'Прошу прощения у Аллаха',
      'I seek forgiveness from Allah',
    ],
  ),
  'Salavot': _BuiltinText(
    ['Salavot', 'Салавот', 'Салават', 'Salawat'],
    ["Payg'ambarimizga salovat", 'Пайғамбаримизга салавот', 'Благословение Пророку', 'Blessings upon the Prophet'],
  ),
};
