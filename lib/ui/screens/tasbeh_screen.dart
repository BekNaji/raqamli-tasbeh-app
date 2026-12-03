import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/strings.dart';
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

const _gold = Color(0xFFE8B94A);
const _rippleLife = Duration(milliseconds: 650);
const _bigRippleLife = Duration(milliseconds: 1100);

class _Ripple {
  _Ripple(this.start, {required this.big});
  final Duration start;
  final bool big;
}

class _TasbehScreenState extends State<TasbehScreen> with TickerProviderStateMixin {
  // Halqaning "bosilish" tebranishi; aylana tugaganda kuchliroq
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
  double _pulseDepth = 0.05;

  // Har bosishda halqadan tarqaladigan to'lqinlar — bitta ticker, setState'siz
  late final _ticker = createTicker(_onTick);
  final _ripples = <_Ripple>[];
  final _rippleClock = ValueNotifier<Duration>(Duration.zero);

  @override
  void dispose() {
    _ticker.dispose();
    _pulse.dispose();
    _rippleClock.dispose();
    super.dispose();
  }

  void _onTick(Duration t) {
    _ripples.removeWhere((r) => t - r.start > (r.big ? _bigRippleLife : _rippleLife));
    _rippleClock.value = t;
    if (_ripples.isEmpty) _ticker.stop();
  }

  void _tap(AppController app) {
    app.tap();
    final nb = app.activeNotebook;
    final lapDone = nb != null && nb.count > 0 && nb.count % nb.target == 0;

    _pulseDepth = lapDone ? 0.1 : 0.05;
    _pulse.forward(from: 0);

    if (MediaQuery.disableAnimationsOf(context)) return;
    if (!_ticker.isActive) {
      _rippleClock.value = Duration.zero;
      _ticker.start();
    }
    final now = _rippleClock.value;
    _ripples.add(_Ripple(now, big: false));
    if (lapDone) _ripples.add(_Ripple(now, big: true));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final nb = app.activeNotebook;
    if (nb == null) return _Empty(onCreate: () => openNotebookForm(context));

    final dhikr = app.dhikrById(nb.dhikrId);
    final p = progressOf(nb);
    final scheme = Theme.of(context).colorScheme;
    final s = S.of(context);

    return Column(
      children: [
        _NotebookPicker(notebook: nb, dhikr: dhikr),
        if (dhikr != null) _DhikrHeader(dhikr: dhikr, showReading: app.settings.reading),
        // Butun o'rta qism bosiladi: onTapDown — barmoq tekkan zahoti sanaydi
        Expanded(
          child: Semantics(
            button: true,
            label: s.countAction,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _tap(app),
              child: LayoutBuilder(
                builder: (context, c) {
                  final size = min(min(c.maxWidth, c.maxHeight) * 0.78, 320.0);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _RipplePainter(
                              clock: _rippleClock,
                              ripples: _ripples,
                              radius: size / 2,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _pulse,
                        builder: (context, child) => Transform.scale(
                          scale: 1 - _pulseDepth * sin(pi * Curves.easeOut.transform(_pulse.value)),
                          child: child,
                        ),
                        child: _CounterRing(
                          size: size,
                          cycle: (nb.count - 1) ~/ nb.target,
                          current: p.current,
                          target: nb.target,
                          fraction: p.fraction,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Text(s.laps(p.laps), style: TextStyle(color: scheme.onSurfaceVariant)),
              const Spacer(),
              Text(s.total(nb.count), style: TextStyle(color: scheme.onSurfaceVariant)),
              const SizedBox(width: 8),
              IconButton(
                tooltip: s.reset,
                icon: const Icon(Icons.restart_alt),
                onPressed: nb.count == 0
                    ? null
                    : () async {
                        if (await confirm(context, s.resetConfirm(nb.name))) {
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
      onTap: () => showSheet(context, title: S.of(context).chooseNotebook, child: const _PickerList()),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Column(
                children: [
                  Text(notebook.name, style: text.titleMedium, overflow: TextOverflow.ellipsis),
                  Text(S.of(context).target(notebook.target), style: text.bodySmall),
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
            subtitle: Text(
              '${switch (app.dhikrById(n.dhikrId)) {
                final d? => S.of(context).dhikrName(d),
                null => '',
              }} · ${progressOf(n).current} / ${n.target}',
            ),
            trailing: n.id == active ? const Icon(Icons.check) : null,
            onTap: () {
              app.setActive(n.id);
              Navigator.pop(context);
            },
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: Text(S.of(context).newNotebook),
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
            hasAr ? dhikr.titleAr : S.of(context).dhikrName(dhikr),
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
          if (S.of(context).dhikrMeaning(dhikr).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                S.of(context).dhikrMeaning(dhikr),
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
  const _CounterRing({
    required this.size,
    required this.cycle,
    required this.current,
    required this.target,
    required this.fraction,
  });

  final double size;
  final int cycle;
  final int current;
  final int target;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      // Progress yoyi yangi qiymatga silliq yetib boradi; yangi aylanada boshidan (animatsiyasiz)
      child: TweenAnimationBuilder<double>(
        key: ValueKey(cycle),
        tween: Tween(begin: fraction, end: fraction),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, f, child) => CustomPaint(
          painter: _RingPainter(
            fraction: f,
            track: scheme.surfaceContainerHighest,
            color: scheme.primary,
            fill: scheme.primaryContainer.withValues(alpha: 0.35),
            bead: _gold,
          ),
          child: child,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: size * 0.36,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  // Yangi raqam pastdan kattalashib chiqadi, eskisi yuqoriga ketib so'nadi
                  transitionBuilder: (child, anim) {
                    final incoming = child.key == ValueKey(current);
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween(begin: Offset(0, incoming ? 0.25 : -0.25), end: Offset.zero).animate(anim),
                        child: ScaleTransition(
                          scale: Tween(begin: incoming ? 0.6 : 1.0, end: 1.0).animate(anim),
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: FittedBox(
                    key: ValueKey(current),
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
                ),
              ),
              Text(
                '/ $target',
                style: TextStyle(fontSize: size * 0.07, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Halqa chetidan tashqariga tarqaluvchi to'lqinlar; aylana tugaganda — katta oltin to'lqin.
class _RipplePainter extends CustomPainter {
  _RipplePainter({required this.clock, required this.ripples, required this.radius, required this.color})
    : super(repaint: clock);

  final ValueNotifier<Duration> clock;
  final List<_Ripple> ripples;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final now = clock.value;
    for (final r in ripples) {
      final life = r.big ? _bigRippleLife : _rippleLife;
      final t = ((now - r.start).inMicroseconds / life.inMicroseconds).clamp(0.0, 1.0);
      final e = Curves.easeOutCubic.transform(t);
      final grow = r.big ? 0.55 : 0.22;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * (r.big ? 0.06 : 0.035) * (1 - t)
        ..color = (r.big ? _gold : color).withValues(alpha: (r.big ? 0.8 : 0.45) * (1 - t));
      canvas.drawCircle(center, radius * (1 + grow * e), paint);
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.radius != radius || old.color != color;
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.track,
    required this.color,
    required this.fill,
    required this.bead,
  });

  final double fraction;
  final Color track;
  final Color color;
  final Color fill;
  final Color bead;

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
      // Yoy uchidagi oltin donacha — tasbeh donasi siljiyotgandek
      final a = -pi / 2 + 2 * pi * fraction;
      final p = center + Offset(cos(a), sin(a)) * radius;
      canvas.drawCircle(p, stroke * 0.95, Paint()..color = bead);
      canvas.drawCircle(p, stroke * 0.4, Paint()..color = Colors.white.withValues(alpha: 0.55));
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track || old.fill != fill || old.bead != bead;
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
            Text(S.of(context).noNotebookTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(S.of(context).noNotebookHint, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(S.of(context).createNotebook),
            ),
          ],
        ),
      ),
    );
  }
}
