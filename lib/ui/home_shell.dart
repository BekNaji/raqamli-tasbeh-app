import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../state/app_controller.dart';
import 'screens/notebooks_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/tasbeh_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Ilova fonga o'tsa yoki yopilsa — yozilmagan bosishlar darhol saqlanadi.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) context.read<AppController>().flush();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    if (app.error != null) {
      return Scaffold(
        body: Center(
          child: Padding(padding: const EdgeInsets.all(24), child: Text(app.error!)),
        ),
      );
    }
    if (!app.ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final s = S.of(context);

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            TasbehScreen(onOpenNotebooks: () => setState(() => _tab = 1)),
            NotebooksScreen(onOpened: () => setState(() => _tab = 0)),
            StatsScreen(visible: _tab == 2),
            const SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.radio_button_checked), label: s.tabTasbeh),
          NavigationDestination(icon: const Icon(Icons.menu_book_outlined), label: s.tabNotebooks),
          NavigationDestination(icon: const Icon(Icons.bar_chart), label: s.tabStats),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), label: s.tabSettings),
        ],
      ),
    );
  }
}
