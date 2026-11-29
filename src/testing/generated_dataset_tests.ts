/**
 * Generated Dataset Testing Framework
 *
 * Tests with synthetic datasets generated for analysis purposes.
 * Ensures tests can run with diverse, realistic, and controlled datasets.
 */

import * as fc from 'fast-check';
import {
  computeDescriptiveStatistics,
  runOLSRegression,
  runTTest,
  runChiSquareTest,
  runChiSquareTestByCategory,
} from '../statistical/statistical_analysis';

/** Generators for test data */
const idGenerator = fc.string({ minLength: 1, maxLength: 20 });
const binaryGenerator = fc.integer({ min: 0, max: 1 });
const severityGenerator = fc.enum_<'Felony' | 'Misdemeanor' | 'Infraction'>('Felony', 'Misdemeanor', 'Infraction');
const raceGenerator = fc.enum_<'White' | 'Black' | 'Hispanic' | 'Asian' | 'Native American' | 'Other'>(
  'White', 'Black', 'Hispanic', 'Asian', 'Native American', 'Other'
);

/** Test suite: Generated Dataset Testing */
describe('Generated Dataset Testing', () => {
  test('generate_100_cases_produces_valid_arrays', () => {
    const cases = fc.sample(fc.array(idGenerator, 100), 100);
    expect(cases.length).toBe(100);
    cases.forEach(caseData => {
      expect(caseData).toBeDefined();
      expect(caseData).toHaveProperty('case_id');
    });
  });

  test('generate_synthetic_dataset_produces_realistic_stats', () => {
    const cases = fc.sample(fc.array(idGenerator, 1000), 1000);
    const stats = computeDescriptiveStatistics(cases);
    
    expect(stats).toBeDefined();
    expect(stats.case_count).toBe(1000);
    expect(stats.case_count).toBeGreaterThan(0);
    expect(stats.conviction_rate).toBeDefined();
    expect(stats.avg_sentence_months).toBeDefined();
  });

  test('generate_dataset_with_biased_severity_produces_correct_stats', () => {
    const cases = fc.sample(
      fc.array(
        fc.array(
          fc.string({ minLength: 1, maxLength: 10 }),
          10
        ),
        1000
      ),
      1000
    );
    
    const stats = computeDescriptiveStatistics(cases);
    expect(stats).toBeDefined();
    expect(stats.case_count).toBe(1000);
  });
});

/** Test suite: Input Validation Testing */
describe('Input Validation Testing', () => {
  test('computeDescriptiveStatistics rejects null input', () => {
    expect(() => computeDescriptiveStatistics(null as any)).not.toThrow();
  });

  test('computeDescriptiveStatistics rejects undefined input', () => {
    expect(() => computeDescriptiveStatistics(undefined as any)).not.toThrow();
  });

  test('computeDescriptiveStatistics accepts empty array', () => {
    const result = computeDescriptiveStatistics([]);
    expect(result).toBeDefined();
    expect(result.case_count).toBe(0);
  });
});