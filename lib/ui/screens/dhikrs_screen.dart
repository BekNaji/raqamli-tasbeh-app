import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/strings.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/dhikr_form.dart';

class DhikrsScreen extends StatelessWidget {
  const DhikrsScreen({super.key});

  Future<void> _remove(BuildContext context, AppController app, Dhikr d) async {
    final s = S.of(context);
    final used = app.usedCount(d.id);
    if (used > 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.dhikrInUse(used))));
      return;
    }
    final ok = await confirm(context, s.deleteDhikrConfirm(s.dhikrName(d)), ok: s.delete);
    if (ok) await app.removeDhikr(d.id);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final scheme = Theme.of(context).colorScheme;
    final s = S.of(context);
    final dhikrs = app.dhikrs;

    return Scaffold(
      appBar: AppBar(title: Text(s.dhikrs)),
      floatingActionButton: FloatingActionButton(
        tooltip: s.newDhikr,
        onPressed: () => openDhikrForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: dhikrs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final d = dhikrs[i];
          return Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(s.dhikrName(d), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      ),
                      if (d.builtin)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Tooltip(
                            message: s.builtinDhikr,
                            child: Icon(Icons.lock_outline, size: 18, color: scheme.onSurfaceVariant),
                          ),
                        )
                      else ...[
                        IconButton(
                          tooltip: s.edit,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => openDhikrForm(context, dhikr: d),
                        ),
                        IconButton(
                          tooltip: s.delete,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _remove(context, app, d),
                        ),
                      ],
                    ],
                  ),
                  if (d.titleAr.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        d.titleAr,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: arabicStyle(context, 22),
                      ),
                    ),
                  if (d.titleR.isNotEmpty) Text(d.titleR, style: TextStyle(color: scheme.primary)),
                  if (s.dhikrMeaning(d).isNotEmpty)
                    Text(s.dhikrMeaning(d), style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
