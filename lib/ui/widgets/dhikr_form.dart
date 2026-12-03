import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/strings.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import 'common.dart';

Future<void> openDhikrForm(BuildContext context, {Dhikr? dhikr}) {
  return showSheet(
    context,
    title: dhikr == null ? S.of(context).newDhikr : S.of(context).editDhikr,
    child: DhikrForm(dhikr: dhikr),
  );
}

class DhikrForm extends StatefulWidget {
  const DhikrForm({super.key, this.dhikr});

  final Dhikr? dhikr;

  @override
  State<DhikrForm> createState() => _DhikrFormState();
}

class _DhikrFormState extends State<DhikrForm> {
  late final _uz = TextEditingController(text: widget.dhikr?.titleUz);
  late final _ar = TextEditingController(text: widget.dhikr?.titleAr);
  late final _r = TextEditingController(text: widget.dhikr?.titleR);
  late final _meaning = TextEditingController(text: widget.dhikr?.meaning);
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_uz, _ar, _r, _meaning]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final app = context.read<AppController>();
    final draft = DhikrDraft(titleUz: _uz.text, titleAr: _ar.text, titleR: _r.text, meaning: _meaning.text);
    final d = widget.dhikr;
    if (d == null) {
      await app.createDhikr(draft);
    } else {
      await app.updateDhikr(d.id, draft);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _uz,
          decoration: InputDecoration(labelText: '${s.name} *'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _ar,
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(labelText: s.arabicSpelling),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _r,
          decoration: InputDecoration(labelText: s.transliteration),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _meaning,
          maxLines: 2,
          decoration: InputDecoration(labelText: s.meaning),
        ),
        const SizedBox(height: 20),
        FilledButton(onPressed: _saving || _uz.text.trim().isEmpty ? null : _save, child: Text(s.save)),
      ],
    );
  }
}
