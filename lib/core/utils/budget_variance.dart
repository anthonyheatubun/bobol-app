/// Client-side plan vs realisasi helpers (no extra API needed).
enum BudgetCompareKind {
  /// Over plan is bad (spending).
  spend,

  /// Under plan is bad (income / saving).
  earn,
}

enum BudgetHealth { empty, aman, mepet, bobol }

class BudgetVariance {
  const BudgetVariance({
    required this.planned,
    required this.realized,
    this.kind = BudgetCompareKind.spend,
  });

  final num planned;
  final num realized;
  final BudgetCompareKind kind;

  num get delta => realized - planned;

  /// Raw realized/planned; may be > 1.
  double get ratio {
    if (planned <= 0) {
      if (realized <= 0) return 0;
      return kind == BudgetCompareKind.spend ? 1.25 : 1;
    }
    return realized / planned;
  }

  double get percentOfPlan => ratio * 100;

  /// 0–1 for progress bars (overshoot clamps to 1).
  double get progress => ratio.clamp(0, 1).toDouble();

  BudgetHealth get health {
    if (planned <= 0 && realized <= 0) return BudgetHealth.empty;
    if (kind == BudgetCompareKind.spend) {
      if (planned <= 0) {
        return realized > 0 ? BudgetHealth.bobol : BudgetHealth.empty;
      }
      final p = percentOfPlan;
      if (p <= 85) return BudgetHealth.aman;
      if (p <= 100) return BudgetHealth.mepet;
      return BudgetHealth.bobol;
    }

    if (planned <= 0) {
      return realized > 0 ? BudgetHealth.aman : BudgetHealth.empty;
    }
    final p = percentOfPlan;
    if (p >= 100) return BudgetHealth.aman;
    if (p >= 70) return BudgetHealth.mepet;
    return BudgetHealth.bobol;
  }

  String get statusLabel => switch (health) {
        BudgetHealth.aman => 'Aman',
        BudgetHealth.mepet => 'Mepet',
        BudgetHealth.bobol =>
          kind == BudgetCompareKind.spend ? 'Bobol' : 'Kurang',
        BudgetHealth.empty => '-',
      };

  String deltaLabel({required String Function(num) format}) {
    final sign = delta > 0 ? '+' : '';
    return '$sign${format(delta)}';
  }
}
