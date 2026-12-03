import '../data/models.dart';

/// Daftar holati: joriy aylanadagi son, tugagan aylanalar va halqa uchun ulush.
/// Maqsadga yetganda (masalan 33/33) halqa to'liq ko'rinadi, keyingi bosishda 1 dan boshlanadi.
({int current, int laps, double fraction}) progressOf(Notebook n) {
  if (n.count <= 0 || n.target <= 0) return (current: 0, laps: 0, fraction: 0);
  final current = (n.count - 1) % n.target + 1;
  return (current: current, laps: n.count ~/ n.target, fraction: current / n.target);
}
