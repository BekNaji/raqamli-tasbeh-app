import 'models.dart';

/// Ma'lumotlar manbai. Asosiy amalga oshirish — [HiveRepository] (faqat lokal).
abstract class TasbehRepository {
  /// O'chirilganlari ham qaytadi (statistikada nomi kerak) — UI o'zi filtrlaydi.
  Future<List<Dhikr>> dhikrs();
  Future<void> addDhikr(DhikrDraft d);
  Future<void> updateDhikr(int id, DhikrDraft d);
  Future<void> deleteDhikr(int id);

  Future<List<Notebook>> notebooks();
  Future<int> addNotebook(NotebookDraft n);
  Future<void> updateNotebook(int id, NotebookDraft n);
  Future<void> setNotebookCount(int id, int count);
  Future<void> deleteNotebook(int id);

  /// Yig'ilgan bosishlarni bitta tranzaksiyada yozadi: daftar sanog'i + kunlik statistika.
  Future<void> applyTaps(List<TapBatch> batches);

  /// [fromDate] (YYYY-MM-DD, shu kun ham kiradi) dan boshlab zikrlar bo'yicha jami; null — barcha vaqt.
  Future<List<StatItem>> stats(String? fromDate);

  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings s);
}
