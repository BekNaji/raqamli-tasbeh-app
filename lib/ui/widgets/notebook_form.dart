import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/strings.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import 'common.dart';

/// Daftar yaratish/tahrirlash oynasini ochadi.
Future<void> openNotebookForm(BuildContext context, {Notebook? notebook}) {
  return showSheet(
    context,
    title: notebook == null ? S.of(context).newNotebook : S.of(context).editNotebook,
    child: NotebookForm(notebook: notebook),
  );
}

class NotebookForm extends StatefulWidget {
  const NotebookForm({super.key, this.notebook});

  final Notebook? notebook;

  @override
  State<NotebookForm> createState() => _NotebookFormState();
}

class _NotebookFormState extends State<NotebookForm> {
  static const presets = [33, 99, 100, 1000];

  late final _name = TextEditingController(text: widget.notebook?.name ?? '');
  late final _target = TextEditingController(text: '${widget.notebook?.target ?? 33}');
  int? _dhikrId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final dhikrs = context.read<AppController>().dhikrs;
    _dhikrId = widget.notebook?.dhikrId ?? (dhikrs.isEmpty ? null : dhikrs.first.id);
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  int? get _targetValue {
    final v = int.tryParse(_target.text.trim());
    return v != null && v > 0 && v <= 1000000 ? v : null;
  }

  Future<void> _save() async {
    final app = context.read<AppController>();
    final dhikr = _dhikrId == null ? null : app.dhikrById(_dhikrId!);
    final target = _targetValue;
    if (dhikr == null || target == null) return;
    setState(() => _saving = true);
    final name = _name.text.trim().isEmpty ? S.of(context).dhikrName(dhikr) : _name.text.trim();
    final draft = NotebookDraft(dhikrId: dhikr.id, name: name, target: target);
    final nb = widget.notebook;
    if (nb == null) {
      await app.createNotebook(draft);
    } else {
      await app.updateNotebook(nb.id, draft);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = S.of(context);
    final dhikrs = app.dhikrs;
    // Tahrirlanayotgan daftarning zikri keyin o'chirilgan bo'lsa ham ro'yxatda ko'rinsin
    final current = _dhikrId == null ? null : app.dhikrById(_dhikrId!);
    final options = [...dhikrs, if (current != null && current.deleted) current];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: s.name, hintText: s.nameHint),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: _dhikrId,
          isExpanded: true,
          decoration: InputDecoration(labelText: s.dhikr),
          items: [
            for (final d in options)
              DropdownMenuItem(
                value: d.id,
                child: Text(s.dhikrName(d), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => setState(() => _dhikrId = v),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _target,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: s.targetCount),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final p in presets)
              ChoiceChip(
                label: Text('$p'),
                selected: _targetValue == p,
                onSelected: (_) => setState(() => _target.text = '$p'),
              ),
          ],
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _saving || _dhikrId == null || _targetValue == null ? null : _save,
          child: Text(s.save),
        ),
      ],
    );
  }
}
