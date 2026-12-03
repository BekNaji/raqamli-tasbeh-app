import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/hive_repository.dart';
import 'services/feedback.dart';
import 'state/app_controller.dart';
import 'ui/home_shell.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final feedback = DeviceFeedback();
  final results = await Future.wait([HiveRepository.open(), feedback.init()]);
  final controller = AppController(results[0] as HiveRepository, feedback);
  controller.init();
  runApp(TasbehApp(controller: controller));
}

class TasbehApp extends StatelessWidget {
  const TasbehApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp(
        title: 'Raqamli Tasbeh',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: const HomeShell(),
      ),
    );
  }
}
