import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/strings.dart';
import '../../state/app_controller.dart';
import '../widgets/common.dart';
import 'dhikrs_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _pickLanguage(BuildContext context, AppController app) {
    final current = app.settings.language;
    showSheet(
      context,
      title: S.of(context).language,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final l in AppLang.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.label),
              selected: l == current,
              trailing: l == current ? const Icon(Icons.check) : null,
              onTap: () {
                Navigator.pop(context);
                app.updateSettings((s) => s.copyWith(language: l));
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = app.settings;
    final t = S.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.tabSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionLabel(t.language),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text((s.language ?? AppLang.uz).label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickLanguage(context, app),
            ),
          ),
          SectionLabel(t.theme),
          SegmentedButton<ThemeChoice>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeChoice.system,
                icon: const Icon(Icons.brightness_auto),
                label: Text(t.themeName(ThemeChoice.system)),
              ),
              ButtonSegment(
                value: ThemeChoice.light,
                icon: const Icon(Icons.light_mode),
                label: Text(t.themeName(ThemeChoice.light)),
              ),
              ButtonSegment(
                value: ThemeChoice.dark,
                icon: const Icon(Icons.dark_mode),
                label: Text(t.themeName(ThemeChoice.dark)),
              ),
            ],
            selected: {s.theme},
            onSelectionChanged: (v) => app.updateSettings((s) => s.copyWith(theme: v.first)),
          ),
          SectionLabel(t.appearance),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(t.transliteration),
                  value: s.reading,
                  onChanged: (v) => app.updateSettings((s) => s.copyWith(reading: v)),
                ),
                SwitchListTile(
                  title: Text(t.sound),
                  value: s.sound,
                  onChanged: (v) => app.updateSettings((s) => s.copyWith(sound: v)),
                ),
                SwitchListTile(
                  title: Text(t.vibration),
                  value: s.haptic,
                  onChanged: (v) => app.updateSettings((s) => s.copyWith(haptic: v)),
                ),
              ],
            ),
          ),
          SectionLabel(t.soundTypeLabel),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in SoundType.values)
                ChoiceChip(
                  label: Text(t.soundName(type)),
                  selected: s.soundType == type,
                  onSelected: (_) => app.setSoundType(type),
                ),
            ],
          ),
          SectionLabel(t.dhikrs),
          Card(
            child: ListTile(
              leading: const Icon(Icons.format_list_bulleted),
              title: Text(t.dhikrList),
              subtitle: Text(t.dhikrCount(app.dhikrs.length)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DhikrsScreen())),
            ),
          ),
          const SizedBox(height: 32),
          Column(
            children: [
              Image.asset('assets/images/logo.png', width: 56, height: 56),
              const SizedBox(height: 8),
              Text(t.appName, style: Theme.of(context).textTheme.titleSmall),
              Text(
                t.localOnly,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
