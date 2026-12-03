import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/hive_repository.dart';
import 'data/models.dart';
import 'services/feedback.dart';
import 'state/app_controller.dart';
import 'ui/home_shell.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Darhol chiziladi: Hive ochilguncha oq ekran emas, yashil splash ko'rinadi
  runApp(const BootApp());
}

Future<AppController> _start() async {
  final feedback = DeviceFeedback();
  final results = await Future.wait([HiveRepository.open(), feedback.init()]);
  final controller = AppController(results[0] as HiveRepository, feedback);
  await controller.init();
  return controller;
}

class BootApp extends StatefulWidget {
  const BootApp({super.key});

  @override
  State<BootApp> createState() => _BootAppState();
}

class _BootAppState extends State<BootApp> {
  final _future = _start();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppController>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasData) return TasbehApp(controller: snap.data!);
        return SplashView(error: snap.hasError ? '${snap.error}' : null);
      },
    );
  }
}

/// Native/HTML splash bilan bir xil ko'rinish — o'tish sezilmaydi.
class SplashView extends StatelessWidget {
  const SplashView({super.key, this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    const cream = Color(0xFFF4ECD2);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: brandGreen,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/splash.png', width: 120, height: 120),
              const SizedBox(height: 28),
              if (error == null)
                const SizedBox.square(
                  dimension: 28,
                  child: CircularProgressIndicator(strokeWidth: 3, color: cream),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: cream, fontSize: 14, decoration: TextDecoration.none),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class TasbehApp extends StatelessWidget {
  const TasbehApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: controller,
      // Faqat mavzu o'zgarganda MaterialApp qayta quriladi
      child: Selector<AppController, ThemeChoice>(
        selector: (_, app) => app.settings.theme,
        builder: (context, theme, child) => MaterialApp(
          title: 'Raqamli Tasbeh',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: switch (theme) {
            ThemeChoice.system => ThemeMode.system,
            ThemeChoice.light => ThemeMode.light,
            ThemeChoice.dark => ThemeMode.dark,
          },
          home: child,
        ),
        child: const HomeShell(),
      ),
    );
  }
}
