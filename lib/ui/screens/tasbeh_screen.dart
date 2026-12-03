import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../../state/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/notebook_form.dart';

class TasbehScreen extends StatefulWidget {
  const TasbehScreen({super.key, required this.onOpenNotebooks});

  final VoidCallback onOpenNotebooks;

  @override
  State<TasbehScreen> createState() => _TasbehScreenState();
}

class _TasbehScreenState extends State<TasbehScreen> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 140));

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _tap(AppController app) {
    app.tap();
    _pulse.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final nb = app.activeNotebook;
    if (nb == null) return _Empty(onCreate: () => openNotebookForm(context));

    final dhikr = app.dhikrById(nb.dhikrId);
    final p = progressOf(nb);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        _NotebookPicker(notebook: nb, dhikr: dhikr),
        if (dhikr != null) _DhikrHeader(dhikr: dhikr, showReading: app.settings.reading),
        // Butun o'rta qism bosiladi: onTapDown — barmoq tekkan zahoti sanaydi
        Expanded(
          child: Semantics(
            button: true,
            label: 'Sanash',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _tap(app),
              child: Center(
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, child) =>
                      Transform.scale(scale: 1 - 0.04 * sin(pi * _pulse.value), child: child),
                  child: _CounterRing(current: p.current, target: nb.target, fraction: p.fraction),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Text('Aylana: ${p.laps}', style: TextStyle(color: scheme.onSurfaceVariant)),
              const Spacer(),
              Text('Jami: ${nb.count}', style: TextStyle(color: scheme.onSurfaceVariant)),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Nolga tushirish',
                icon: const Icon(Icons.restart_alt),
                onPressed: nb.count == 0
                    ? null
                    : () async {
                        if (await confirm(context, '"${nb.name}" sanog\'i nolga tushirilsinmi?')) {
                          await app.resetNotebook(nb.id);
                        }
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotebookPicker extends StatelessWidget {
  const _NotebookPicker({required this.notebook, required this.dhikr});

  final Notebook notebook;
  final Dhikr? dhikr;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => showSheet(context, title: 'Daftarni tanlang', child: const _PickerList()),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Column(
                children: [
                  Text(notebook.name, style: text.titleMedium, overflow: TextOverflow.ellipsis),
                  Text('Maqsad: ${notebook.target}', style: text.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.expand_more),
          ],
        ),
      ),
    );
  }
}

class _PickerList extends StatelessWidget {
  const _PickerList();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final active = app.activeNotebook?.id;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final n in app.notebooks)
          ListTile(
            contentPadding: EdgeInsets.zero,
            selected: n.id == active,
            title: Text(n.name),
            subtitle: Text('${app.dhikrById(n.dhikrId)?.titleUz ?? ''} · ${progressOf(n).current} / ${n.target}'),
            trailing: n.id == active ? const Icon(Icons.check) : null,
            onTap: () {
              app.setActive(n.id);
              Navigator.pop(context);
            },
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Yangi daftar'),
          onPressed: () {
            Navigator.pop(context);
            openNotebookForm(context);
          },
        ),
      ],
    );
  }
}

class _DhikrHeader extends StatelessWidget {
  const _DhikrHeader({required this.dhikr, required this.showReading});

  final Dhikr dhikr;
  final bool showReading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasAr = dhikr.titleAr.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            hasAr ? dhikr.titleAr : dhikr.titleUz,
            textAlign: TextAlign.center,
            textDirection: hasAr ? TextDirection.rtl : null,
            style: arabicStyle(context, hasAr ? 34 : 28),
          ),
          if (showReading && hasAr && dhikr.titleR.isNotEmpty)
            Text(
              dhikr.titleR,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: scheme.primary),
            ),
          if (dhikr.meaning.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                dhikr.meaning,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

class _CounterRing extends StatelessWidget {
  const _CounterRing({required this.current, required this.target, required this.fraction});

  final int current;
  final int target;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, c) {
        final size = min(min(c.maxWidth, c.maxHeight) * 0.85, 320.0);
        return SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RingPainter(
              fraction: fraction,
              track: scheme.surfaceContainerHighest,
              color: scheme.primary,
              fill: scheme.primaryContainer.withValues(alpha: 0.35),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    child: Text(
                      '$current',
                      style: TextStyle(
                        fontSize: size * 0.28,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Text('/ $target', style: TextStyle(fontSize: size * 0.07, color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.fraction, required this.track, required this.color, required this.fill});

  final double fraction;
  final Color track;
  final Color color;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.045;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - stroke / 2;
    canvas.drawCircle(center, radius - stroke / 2, Paint()..color = fill);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, paint..color = track);
    if (fraction > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * fraction,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track || old.fill != fill;
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', width: 96, height: 96),
            const SizedBox(height: 16),
            const Text("Hali daftar yo'q", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text('Zikr va maqsadni tanlab, birinchi daftaringizni yarating', textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(onPressed: onCreate, icon: const Icon(Icons.add), label: const Text('Daftar yaratish')),
          ],
        ),
      ),
    );
  }
}
