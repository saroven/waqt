import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/zakat/zakat_calculator.dart';
import '../theme/waqt_theme.dart';
import '../widgets/glass.dart';

class ZakatScreen extends StatefulWidget {
  final AppState state;

  const ZakatScreen({super.key, required this.state});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final Map<ZakatField, TextEditingController> _fields = {
    for (final f in ZakatField.values) f: TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _fill(widget.state.zakatInputs);
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(ZakatInputs inputs) {
    for (final e in _fields.entries) {
      final v = inputs[e.key];
      // Three decimals, without trailing zeros.
      e.value.text = v == 0
          ? ''
          : v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final z = widget.state.zakatInputs;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final unit = z.unit == MetalUnit.bhori ? s.bhori : s.gram;
    final nisab = z.nisab;

    Widget field(ZakatField f, String label) => TextField(
          controller: _fields[f],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: label),
          onChanged: (v) => widget.state.setZakatInputs(
            widget.state.zakatInputs.withValue(f, ZakatInputs.parse(v)),
          ),
        );
    Widget pair(ZakatField a, String la, ZakatField b, String lb) => Row(
          children: [
            Expanded(child: field(a, la)),
            const SizedBox(width: 10),
            Expanded(child: field(b, lb)),
          ],
        );
    const gap = SizedBox(height: 12);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(s.zakatTitle),
        actions: [
          IconButton(
            tooltip: s.clearAll,
            onPressed: z.values.values.any((v) => v > 0)
                ? () {
                    final cleared = ZakatInputs(unit: z.unit, basis: z.basis);
                    widget.state.setZakatInputs(cleared);
                    _fill(cleared);
                  }
                : null,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: pagePadding(context),
        children: [
          HeroPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.zakatDue,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    s.formatMoney(z.zakatDue),
                    style: const TextStyle(
                      fontSize: 40,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  nisab == null
                      ? s.nisabNeedPrice
                      : z.isDue
                          ? s.aboveNisab
                          : s.belowNisab,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: WaqtColors.heroGold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 18,
                  runSpacing: 4,
                  children: [
                    for (final (label, value) in [
                      (s.zakatNet, z.netAssets),
                      if (nisab != null) (s.nisab, nisab),
                    ])
                      Text(
                        '$label: ${s.formatMoney(value)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (z.missingPrice) ...[
            const SizedBox(height: 12),
            GlassCard(
              tint: scheme.secondary,
              padding: const EdgeInsets.all(12),
              child: Text(
                s.zakatMissingPrice,
                style: TextStyle(fontSize: 12.5, color: scheme.secondary),
              ),
            ),
          ],
          const SizedBox(height: 14),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.nisabBasis, style: TextStyle(fontSize: 13, color: muted)),
                const SizedBox(height: 6),
                SegmentedButton<NisabBasis>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: NisabBasis.silver,
                      label: Text(s.silver),
                    ),
                    ButtonSegment(value: NisabBasis.gold, label: Text(s.gold)),
                  ],
                  selected: {z.basis},
                  onSelectionChanged: (v) =>
                      widget.state.setZakatInputs(z.withBasis(v.first)),
                ),
                const SizedBox(height: 14),
                Text(s.weightUnit, style: TextStyle(fontSize: 13, color: muted)),
                const SizedBox(height: 6),
                SegmentedButton<MetalUnit>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: MetalUnit.bhori, label: Text(s.bhori)),
                    ButtonSegment(value: MetalUnit.gram, label: Text(s.gram)),
                  ],
                  selected: {z.unit},
                  onSelectionChanged: (v) {
                    final next = z.withUnit(v.first);
                    widget.state.setZakatInputs(next);
                    _fill(next);
                  },
                ),
              ],
            ),
          ),
          SectionLabel(s.assets),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                field(ZakatField.cash, s.zakatCash),
                gap,
                pair(
                  ZakatField.goldWeight,
                  s.weightOf(s.gold, unit),
                  ZakatField.goldPrice,
                  s.pricePer(unit),
                ),
                gap,
                pair(
                  ZakatField.silverWeight,
                  s.weightOf(s.silver, unit),
                  ZakatField.silverPrice,
                  s.pricePer(unit),
                ),
                gap,
                field(ZakatField.business, s.zakatBusiness),
                gap,
                field(ZakatField.receivables, s.zakatReceivables),
                gap,
                field(ZakatField.debts, '− ${s.zakatDebts}'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            s.zakatNote,
            style: TextStyle(fontSize: 12, height: 1.45, color: muted),
          ),
        ],
      ),
    );
  }
}
