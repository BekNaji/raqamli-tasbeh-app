import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/strings.dart';
import '../../state/app_controller.dart';
import '../../state/progress.dart';
import '../widgets/common.dart';
import '../widgets/notebook_form.dart';

class NotebooksScreen extends StatelessWidget {
  const NotebooksScreen({super.key, required this.onOpened});

  /// Daftar bosilganda Tasbeh tabiga o'tish uchun.
  final VoidCallback onOpened;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final active = app.activeNotebook?.id;
    final scheme = Theme.of(context).colorScheme;
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.tabNotebooks)),
      floatingActionButton: FloatingActionButton(
        tooltip: s.newNotebook,
        onPressed: () => openNotebookForm(context),
        child: const Icon(Icons.add),
      ),
      body: app.notebooks.isEmpty
          ? Center(child: Text(s.notebooksEmpty))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: app.notebooks.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final n = app.notebooks[i];
                final p = progressOf(n);
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: n.id == active ? BorderSide(color: scheme.primary, width: 1.5) : BorderSide.none,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      app.setActive(n.id);
                      onOpened();
                    },
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 4, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(n.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                                    Text(switch (app.dhikrById(n.dhikrId)) {
                                      final d? => s.dhikrName(d),
                                      null => '',
                                    }, style: TextStyle(color: scheme.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: s.edit,
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => openNotebookForm(context, notebook: n),
                              ),
                              IconButton(
                                tooltip: s.delete,
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  if (await confirm(context, s.deleteNotebookConfirm(n.name), ok: s.delete)) {
                                    await app.removeNotebook(n.id);
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(value: p.fraction, minHeight: 6),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text('${p.current} / ${n.target}'),
                                if (p.laps > 0) Text('  ×${p.laps}', style: TextStyle(color: scheme.primary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
