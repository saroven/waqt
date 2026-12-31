import 'dart:convert';

enum MetalUnit {
  gram(1),

  /// Traditional South Asian unit (1 bhori/tola = 11.664 g).
  bhori(11.664);

  final double grams;
  const MetalUnit(this.grams);
}

enum NisabBasis { silver, gold }

enum ZakatField {
  cash,
  goldWeight,
  goldPrice,
  silverWeight,
  silverPrice,
  business,
  receivables,
  debts,
}

/// Zakat on wealth: 2.5% of net zakatable assets once they reach the Nisab.
class ZakatInputs {
  /// 7.5 bhori of gold / 52.5 bhori of silver.
  static const double goldNisabGrams = 87.48;
  static const double silverNisabGrams = 612.36;
  static const double rate = 0.025;

  final MetalUnit unit;
  final NisabBasis basis;
  final Map<ZakatField, double> values;

  const ZakatInputs({
    this.unit = MetalUnit.bhori,
    this.basis = NisabBasis.silver,
    this.values = const {},
  });

  double operator [](ZakatField f) => values[f] ?? 0;

  double get goldValue => this[ZakatField.goldWeight] * this[ZakatField.goldPrice];
  double get silverValue =>
      this[ZakatField.silverWeight] * this[ZakatField.silverPrice];

  double get totalAssets =>
      this[ZakatField.cash] +
      goldValue +
      silverValue +
      this[ZakatField.business] +
      this[ZakatField.receivables];

  double get netAssets {
    final net = totalAssets - this[ZakatField.debts];
    return net < 0 ? 0 : net;
  }

  /// Null until the price of the chosen metal is known.
  double? get nisab {
    final gold = basis == NisabBasis.gold;
    final price = this[gold ? ZakatField.goldPrice : ZakatField.silverPrice];
    if (price <= 0) return null;
    return (gold ? goldNisabGrams : silverNisabGrams) / unit.grams * price;
  }

  bool get isDue => nisab != null && netAssets >= nisab!;
  double get zakatDue => isDue ? netAssets * rate : 0;

  /// A metal is owned but its price is missing, so the total is too low.
  bool get missingPrice =>
      (this[ZakatField.goldWeight] > 0 && this[ZakatField.goldPrice] <= 0) ||
      (this[ZakatField.silverWeight] > 0 && this[ZakatField.silverPrice] <= 0);

  ZakatInputs withValue(ZakatField f, double v) =>
      ZakatInputs(unit: unit, basis: basis, values: {...values, f: v});

  ZakatInputs withBasis(NisabBasis b) =>
      ZakatInputs(unit: unit, basis: b, values: values);

  /// Converts weights and per-unit prices so the money amounts are unchanged.
  ZakatInputs withUnit(MetalUnit next) {
    if (next == unit) return this;
    final k = unit.grams / next.grams;
    return ZakatInputs(
      unit: next,
      basis: basis,
      values: {
        for (final e in values.entries)
          e.key: switch (e.key) {
            ZakatField.goldWeight || ZakatField.silverWeight => e.value * k,
            ZakatField.goldPrice || ZakatField.silverPrice => e.value / k,
            _ => e.value,
          },
      },
    );
  }

  String encode() => jsonEncode({
        'unit': unit.name,
        'basis': basis.name,
        'values': {for (final e in values.entries) e.key.name: e.value},
      });

  /// Falls back to empty inputs on anything malformed.
  factory ZakatInputs.decode(String? raw) {
    if (raw == null) return const ZakatInputs();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final v = j['values'] as Map<String, dynamic>;
      return ZakatInputs(
        unit: MetalUnit.values.byName(j['unit'] as String),
        basis: NisabBasis.values.byName(j['basis'] as String),
        values: {
          for (final f in ZakatField.values)
            if (v[f.name] is num) f: (v[f.name] as num).toDouble(),
        },
      );
    } catch (_) {
      return const ZakatInputs();
    }
  }

  /// Accepts Bangla or Latin digits and thousands separators.
  static double parse(String input) {
    final latin = input.replaceAllMapped(
      RegExp('[০-৯]'),
      (m) => '${m[0]!.codeUnitAt(0) - 0x09E6}',
    );
    final v = double.tryParse(latin.replaceAll(RegExp(r'[,\s]'), ''));
    return v == null || !v.isFinite || v < 0 ? 0 : v;
  }
}
