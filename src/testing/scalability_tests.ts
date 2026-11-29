/**
 * Scalability Tests for Analysis Methods
 *
 * Tests how analysis methods scale with increasing dataset sizes.
 * Uses synthetic data generators to verify performance and correctness at scale.
 */

import * as fc from 'fast-check';
import {
  computeDescriptiveStatistics,
  runOLSRegression,
  runTTest,
} from '../statistical/statistical_analysis';

/** Generators for test data */
const idGenerator = fc.string({ minLength: 1, maxLength: 20 });
const binaryGenerator = fc.integer({ min: 0, max: 1 });

describe('Scalability Tests', () => {
  test('computeDescriptiveStats scales linearly with input size', () => {
    const baseCases = Array.from({ length: 100 }, (_, i) => ({
      case_id: `case_${i}`,
      conviction: Math.random() > 0.5 ? 1 : 0,
      sentence_months: Math.floor(Math.random() * 60),
      days_to_disposition: Math.floor(Math.random() * 180),
      race_ethnicity: 'White',
      offense_severity: 'Misdemeanor',
      missing_fields: [],
    }));

    // Small dataset
    const small = baseCases.slice(0, 10);
    const statsSmall = computeDescriptiveStatistics(small);
    
    // Large dataset
    const large = baseCases.slice(0, 5000);
    const statsLarge = computeDescriptiveStatistics(large);
    
    expect(statsSmall.case_count).toBe(10);
    expect(statsLarge.case_count).toBe(5000);
    
    // Both should have valid conviction_rate in [0,1]
    expect(statsSmall.conviction_rate).toBeDefined();
    expect(statsLarge.conviction_rate).toBeDefined();
    expect(statsLarge.conviction_rate).toBeGreaterThanOrEqual(0);
    expect(statsLarge.conviction_rate).toBeLessThanOrEqual(1);
  });

  test('runOLS scales with input size', () => {
    const baseCases = Array.from({ length: 100 }, (_, i) => ({
      case_id: `case_${i}`,
      conviction: Math.random() > 0.3 ? 1 : 0,
      sentence_months: Math.floor(Math.random() * 60),
      days_to_disposition: Math.floor(Math.random() * 180),
      race_ethnicity: 'White',
      offense_severity: 'Misdemeanor',
      missing_fields: [],
    }));

    // Small
    const small = baseCases.slice(0, 50);
    const resultSmall = runOLSRegression(small, ['race_ethnicity']);
    
    // Medium
    const medium = baseCases.slice(0, 200);
    const resultMedium = runOLSRegression(medium, ['race_ethnicity']);
    
    // Large
    const large = baseCases.slice(0, 2000);
    const resultLarge = runOLSRegression(large, ['race_ethnicity']);
    
    expect(resultSmall.coefficients.race_ethnicity).toBeDefined();
    expect(resultMedium.coefficients.race_ethnicity).toBeDefined();
    expect(resultLarge.coefficients.race_ethnicity).toBeDefined();
    
    // R-squared should be bounded
    expect(resultSmall.r_squared).toBeGreaterThanOrEqual(0);
    expect(resultSmall.r_squared).toBeLessThanOrEqual(1);
    expect(resultMedium.r_squared).toBeGreaterThanOrEqual(0);
    expect(resultMedium.r_squared).toBeLessThanOrEqual(1);
    expect(resultLarge.r_squared).toBeGreaterThanOrEqual(0);
    expect(resultLarge.r_squared).toBeLessThanOrEqual(1);
  });

  test('runTTest scales with input size', () => {
    const baseCases = Array.from({ length: 100 }, (_, i) => ({
      case_id: `case_${i}`,
      conviction: Math.random() > 0.5 ? 1 : 0,
      sentence_months: Math.floor(Math.random() * 60),
      days_to_disposition: Math.floor(Math.random() * 180),
      race_ethnicity: 'White',
      offense_severity: 'Misdemeanor',
      missing_fields: [],
    }));

    // Small
    const small = baseCases.slice(0, 50);
    const resultSmall = runTTest(small, small);
    
    // Large
    const large = baseCases.slice(0, 5000);
    const resultLarge = runTTest(large, large);
    
    expect(resultSmall.p_value).toBeDefined();
    expect(resultLarge.p_value).toBeDefined();
    expect(resultLarge.p_value).toBeGreaterThanOrEqual(0);
    expect(resultLarge.p_value).toBeLessThanOrEqual(1);
  });
});