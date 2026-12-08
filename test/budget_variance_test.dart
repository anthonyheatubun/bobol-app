import 'package:bobol_app/core/utils/budget_variance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BudgetVariance spend', () {
    test('aman under 85%', () {
      const v = BudgetVariance(planned: 100, realized: 80);
      expect(v.health, BudgetHealth.aman);
      expect(v.percentOfPlan, 80);
      expect(v.progress, 0.8);
    });

    test('mepet between 85 and 100', () {
      const v = BudgetVariance(planned: 100, realized: 95);
      expect(v.health, BudgetHealth.mepet);
    });

    test('bobol over plan', () {
      const v = BudgetVariance(planned: 100, realized: 120);
      expect(v.health, BudgetHealth.bobol);
      expect(v.delta, 20);
      expect(v.progress, 1);
    });
  });

  group('BudgetVariance earn', () {
    test('aman when target met', () {
      const v = BudgetVariance(
        planned: 100,
        realized: 100,
        kind: BudgetCompareKind.earn,
      );
      expect(v.health, BudgetHealth.aman);
      expect(v.statusLabel, 'Aman');
    });

    test('kurang when far under', () {
      const v = BudgetVariance(
        planned: 100,
        realized: 40,
        kind: BudgetCompareKind.earn,
      );
      expect(v.health, BudgetHealth.bobol);
      expect(v.statusLabel, 'Kurang');
    });
  });
}
