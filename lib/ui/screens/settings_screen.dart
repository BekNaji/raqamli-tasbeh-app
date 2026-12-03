import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../widgets/common.dart';
import 'dhikrs_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = app.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Sozlamalar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const SectionLabel('Mavzu'),
          SegmentedButton<ThemeChoice>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ThemeChoice.system, icon: Icon(Icons.brightness_auto), label: Text('Tizim')),
              ButtonSegment(value: ThemeChoice.light, icon: Icon(Icons.light_mode), label: Text("Yorug'")),
              ButtonSegment(value: ThemeChoice.dark, icon: Icon(Icons.dark_mode), label: Text("Qorong'i")),
            ],
            selected: {s.theme},
            onSelectionChanged: (v) => app.updateSettings((s) => s.copyWith(theme: v.first)),
          ),
          const SectionLabel("Ko'rinish va effektlar"),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text("Lotincha o'qilishi"),
                  value: s.reading,
                  onChanged: (v) => app.updateSettings((s) => s.copyWith(reading: v)),
                ),
                SwitchListTile(
                  title: const Text('Ovoz'),
                  value: s.sound,
                  onChanged: (v) => app.updateSettings((s) => s.copyWith(sound: v)),
                ),
                SwitchListTile(
                  title: const Text('Vibratsiya'),
                  value: s.haptic,
                  onChanged: (v) => app.updateSettings((s) => s.copyWith(haptic: v)),
                ),
              ],
            ),
          ),
          const SectionLabel('Ovoz turi (bosib eshiting)'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in SoundType.values)
                ChoiceChip(
                  label: Text(t.label),
                  selected: s.soundType == t,
                  onSelected: (_) => app.setSoundType(t),
                ),
            ],
          ),
          const SectionLabel('Zikrlar'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.format_list_bulleted),
              title: const Text('Zikrlar ro\'yxati'),
              subtitle: Text('${app.dhikrs.length} ta zikr'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DhikrsScreen())),
            ),
          ),
          const SizedBox(height: 32),
          Column(
            children: [
              Image.asset('assets/images/logo.png', width: 56, height: 56),
              const SizedBox(height: 8),
              Text('Raqamli Tasbeh', style: Theme.of(context).textTheme.titleSmall),
              Text(
                "Ma'lumotlar faqat shu qurilmada saqlanadi",
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
