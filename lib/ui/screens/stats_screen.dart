import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/strings.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.visible});

  /// Tab ochilganda statistika qayta yuklanadi.
  final bool visible;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatPeriod _period = StatPeriod.daily;
  Future<List<StatItem>>? _future;

  @override
  void didUpdateWidget(StatsScreen old) {
    super.didUpdateWidget(old);
    if (widget.visible && !old.visible) _load();
  }

  void _load() => setState(() => _future = context.read<AppController>().stats(_period));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = S.of(context);
    final app = context.read<AppController>();
    return Scaffold(
      appBar: AppBar(title: Text(s.tabStats)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SegmentedButton<StatPeriod>(
            showSelectedIcon: false,
            segments: [for (final p in StatPeriod.values) ButtonSegment(value: p, label: Text(s.period(p)))],
            selected: {_period},
            onSelectionChanged: (sel) {
              _period = sel.first;
              _load();
            },
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<StatItem>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final items = snap.data ?? const [];
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(child: Text(s.statsEmpty)),
                );
              }
              final total = items.fold<int>(0, (sum, i) => sum + i.total);
              final maxV = items.first.total;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: scheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(s.totalLabel, style: TextStyle(color: scheme.onPrimaryContainer)),
                          Text(
                            '$total',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w700,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final i in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(switch (app.dhikrById(i.dhikrId)) {
                                  final d? => s.dhikrName(d),
                                  null => i.title,
                                }),
                              ),
                              Text('${i.total}', style: const TextStyle(fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(value: i.total / maxV, minHeight: 8),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
