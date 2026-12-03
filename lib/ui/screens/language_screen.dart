import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../state/app_controller.dart';

/// Birinchi ishga tushirishda ko'rsatiladi: tilni tanlang.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: Image.asset('assets/images/logo.png', width: 96, height: 96)),
                  const SizedBox(height: 20),
                  Text(
                    'Tilni tanlang · Тилни танланг\nВыберите язык · Choose language',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  for (final l in AppLang.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          title: Text(l.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                          trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                          onTap: () => context.read<AppController>().updateSettings((s) => s.copyWith(language: l)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
