import 'package:material_ui/material_ui.dart';

const brandGreen = Color(0xFF2E7D5B);

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: brandGreen, brightness: brightness);
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    bottomSheetTheme: const BottomSheetThemeData(
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  );
}

/// Arabcha matn uslubi (tizimdagi arab shrifti ishlatiladi).
TextStyle arabicStyle(BuildContext context, double size) => TextStyle(
      fontSize: size,
      height: 1.6,
      color: Theme.of(context).colorScheme.onSurface,
    );
