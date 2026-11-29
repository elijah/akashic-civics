/**
 * Invariant Testing Framework
 *
 * Tests statistical invariants using fast-check across analysis outputs.
 * Ensures analysis results always satisfy critical property constraints
 * regardless of input variations.
 */

import * as fc from 'fast-check';
import {
  computeDescriptiveStatistics,
  runOLSRegression,
  performTwoProportionZTest,
  calculateEffectSize,
  calculateOddsRatio,
} from '../statistical/statistical_analysis';

/** Generators for test data */
const caseIdGenerator = fc.string({ minLength: 1, maxLength: 20 });
const binaryGenerator = fc.integer({ min: 0, max: 1 });
const severityGenerator = fc.enum_<'Felony' | 'Misdemeanor' | 'Infraction'>(
  'Felony',
  'Misdemeanor',
  'Infraction'
);
const raceGenerator = fc.enum_<'White' | 'Black' | 'Hispanic' | 'Asian' | 'Native American' | 'Other'>(
  'White', 'Black', 'Hispanic', 'Asian', 'Native American', 'Other'
);

/** Test suite: Descriptive Statistics Invariants */
describe('Descriptive Statistics Invariants', () => {
  test('conviction_rate is always in [0, 1]', () => {
    fc.assert(
      fc.property(caseIdGenerator, binaryGenerator, (id, conviction) => {
        const cases = [
          { case_id: id, conviction, sentence_months: 12, days_to_disposition: 30,
            race_ethnicity: 'White', offense_severity: 'Misdemeanor', missing_fields: [] },
        ];
        const stats = computeDescriptiveStats(cases);
        return stats.conviction_rate >= 0 && stats.conviction_rate <= 1;
      })
    );
  });

  test('case_count matches input array length', () => {
    fc.assert(
      fc.property(caseIdGenerator, (id, conviction) => {
        const cases = [
          { case_id: id, conviction, sentence_months: 12, days_to_disposition: 30,
            race_ethnicity: 'White', offense_severity: 'Misdemeanor', missing_fields: [] },
        ];
        const stats = computeDescriptiveStats(cases);
        return stats.case_count === 1;
      })
    );
  });

  test('recidivism_rate is always in [0, 1] when defined', () => {
    fc.assert(
      fc.property(caseIdGenerator, (id, conviction) => {
        const cases = [
          { case_id: id, conviction, sentence_months: 12, days_to_disposition: 30,
            race_ethnicity: 'White', offense_severity: 'Misdemeanor', missing_fields: [] },
        ];
        const stats = computeDescriptiveStats(cases);
        return isNaN(stats.recidivism_rate) || stats.recidivism_rate >= 0 && stats.recidivism_rate <= 1;
      })
    );
  });

  test('avg_sentence_months is finite for valid inputs', () => {
    fc.assert(
      fc.property(
        fc.integer({ min: 1, max: 1000 }),
        (n) => {
          const cases = Array.from({ length: n }, (_, i) => ({
            case_id: `case_${i}`,
            conviction: binaryGenerator(),
            sentence_months: Math.floor(Math.random() * 360),
            days_to_disposition: Math.floor(Math.random() * 180),
            race_ethnicity: raceGenerator(),
            offense_severity: severityGenerator(),
            missing_fields: [],
          }));
          const stats = computeDescriptiveStats(cases);
          return isNaN(stats.avg_sentence_months) || stats.avg_sentence_months >= 0;
        }
      )
    );
  });
});

/** Test suite: Effect Size Invariants */
describe('Effect Size Invariants', () => {
  test('effect size is symmetric: calcEffectSize(p1, p2) = -calcEffectSize(p2, p1)', () => {
    fc.assert(
      fc.property(
        fc.integer({ min: 0, max: 99 }),
        fc.integer({ min: 0, max: 99 }),
        (p1, p2) => {
          const e1 = calcEffectSize(p1 / 100, p2 / 100);
          const e2 = calcEffectSize(p2 / 100, p1 / 100);
          return Math.abs(e1 + e2) < 0.001; // approximately symmetric
        }
      )
    );
  });

  test('effect size is 0 when proportions are equal', () => {
    fc.assert(
      fc.property(
        fc.integer({ min: 1, max: 99 }),
        (p) => {
          const effect = calcEffectSize(p / 100, p / 100);
          return Math.abs(effect) < 0.0000001;
        }
      )
    );
  });

  test('effect size is finite for valid probability inputs', () => {
    fc.assert(
      fc.property(
        fc.integer({ min: 0, max: 100 }),
        fc.integer({ min: 0, max: 100 }),
        (p1, p2) => {
          const e = calcEffectSize(p1 / 100, p2 / 100);
          return isFinite(e) && !isNaN(e);
        }
      )
    );
  });
});

/** Test suite: Z-Test Invariants */
describe('Z-Test Invariants', () => {
  test('p-value is always in [0, 1]', () => {
    fc.assert(
      fc.property(
        fc.integer({ min: 0, max: 100 }),
        fc.integer({ min: 1, max: 10000 }),
        fc.integer({ min: 0, max: 100 }),
        fc.integer({ min: 1, max: 10000 }),
        (p1, n1, p2, n2) => {
          const result = zTest(p1 / 100, n1, p2 / 100, n2);
          return result.p_value >= 0 && result.p_value <= 1;
        }
      )
    );
  });

  test('p-value is ~1 when proportions are equal', () => {
    fc.assert(
      fc.property(
        fc.integer({ min: 10, max: 90 }),
        fc.integer({ min: 100, max: 10000 }),
        (p, n) => {
          const result = zTest(p / 100, n, p / 100, n);
          return result.p_value > 0.9;
        }
      )
    );
  });

  test('z-statistic sign matches proportion direction', () => {
    fc.assert(
      fc.property(
        fc.integer({ min: 0, max: 50 }),
        fc.integer({ min: 100, max: 5000 }),
        fc.integer({ min: 0, max: 50 }),
        fc.integer({ min: 100, max: 5000 }),
        (p1, n1, p2, n2) => {
          const result = zTest(p1 / 100, n1, p2 / 100, n2);
          if (p1 > p2) return result.z_statistic > 0;
          if (p1 < p2) return result.z_statistic < 0;
          return Math.abs(result.z_statistic) < 0.01;
        }
      )
    );
  });
});

/** Test suite: OLS Regression Invariants */
describe('OLS Regression Invariants', () => {
  test('R-squared is in [0, 1] when defined', () => {
    fc.assert(
      fc.property(
        caseIdGenerator,
        fc.array(fc.string({ minLength: 1, maxLength: 10 }), { minLength: 1, maxLength: 5 }),
        (cases, predictors) => {
          const result = runOLS(cases as any, predictors);
          if (isNaN(result.r_squared)) return true;
          return result.r_squared >= 0 && result.r_squared <= 1;
        }
      )
    );
  });

  test('adjusted R-squared <= R-squared', () => {
    fc.assert(
      fc.property(
        caseIdGenerator,
        fc.array(fc.string({ minLength: 1, maxLength: 10 }), { minLength: 1, maxLength: 5 }),
        (cases, predictors) => {
          const result = runOLS(cases as any, predictors);
          if (isNaN(result.r_squared) || isNaN(result.adjusted_r_squared)) return true;
          return result.adjusted_r_squared <= result.r_squared;
        }
      )
    );
  });

  test('OLS coefficients are finite for valid inputs', () => {
    fc.assert(
      fc.property(
        caseIdGenerator,
        fc.array(fc.string({ minLength: 1, maxLength: 10 }), { minLength: 1, maxLength: 3 }),
        (cases, predictors) => {
          const result = runOLS(cases as any, predictors);
          return isFinite(result.coefficients?.[predictors?.[0] || ''] || 0);
        }
      )
    );
  });
});

/** Test suite: Chi-Square Test Invariants */
describe('Chi-Square Test Invariants', () => {
  test('p-value is in [0, 1]', () => {
    fc.assert(
      fc.property(
        fc.enum_<'Felony' | 'Misdemeanor' | 'Infraction'>( 'Felony', 'Misdemeanor', 'Infraction'),
        fc.enum_<'White' | 'Black' | 'Hispanic' | 'Asian' | 'Native American' | 'Other'>('White', 'Black', 'Hispanic', 'Asian', 'Native American', 'Other'),
        fc.enum_<'Felony' | 'Misdemeanor' | 'Infraction'>('Felony', 'Misdemeanor', 'Infraction'),
        fc.enum_<'White' | 'Black' | 'Hispanic' | 'Asian' | 'Native American' | 'Other'>('White', 'Black', 'Hispanic', 'Asian', 'Native American', 'Other'),
        (severity, race1, severity2, race2) => {
          const result = runChiSquareTest(severity, race1, severity2, race2);
          return result.p_value >= 0 && result.p_value <= 1;
        }
      )
    );
  });
});

/** Test suite: T-Test Invariants */
describe('T-Test Invariants', () => {
  test('p-value is in [0, 1]', () => {
    fc.assert(
      fc.property(
        fc.array(fc.integer({ min: 0, max: 100 }), { minLength: 5, maxLength: 30 }),
        fc.array(fc.integer({ min: 0, max: 100 }), { minLength: 5, maxLength: 30 }),
        (group1, group2) => {
          const result = runTTest(group1, group2);
          return result.p_value >= 0 && result.p_value <= 1;
        }
      )
    );
  });

  test('mean difference is finite', () => {
    fc.assert(
      fc.property(
        fc.array(fc.integer({ min: 0, max: 100 }), { minLength: 5, maxLength: 30 }),
        fc.array(fc.integer({ min: 0, max: 100 }), { minLength: 5, maxLength: 30 }),
        (group1, group2) => {
          const result = runTTest(group1, group2);
          return isFinite(result.mean_diff);
        }
      )
    );
  });
});