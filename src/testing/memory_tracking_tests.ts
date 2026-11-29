/**
 * Memory Usage Tracking Tests
 *
 * Tests memory usage across analysis operations to detect leaks and
 * ensure operations stay within expected bounds.
 */

import * as fc from 'fast-check';
import {
  computeDescriptiveStatistics,
  runOLSRegression,
  runTTest,
} from '../statistical/statistical_analysis';

describe('Memory Usage Tracking', () => {
  test('computeDescriptiveStats memory is bounded for large inputs', () => {
    fc.assert(
      fc.property(fc.integer({ min: 10, max: 10000 }), (n) => {
        const cases = Array.from({ length: n }, (_, i) => ({
          case_id: `case_${i}`,
          conviction: Math.round(Math.random()),
          sentence_months: Math.floor(Math.random() * 360),
          days_to_disposition: Math.floor(Math.random() * 180),
          race_ethnicity: 'White',
          offense_severity: 'Misdemeanor',
          missing_fields: [],
        }));
        
        const before = process.memoryUsage().heapUsed;
        const stats = computeDescriptiveStatistics(cases);
        const after = process.memoryUsage().heapUsed;
        
        const diff = after - before;
        // Memory should not grow super-linearly; for 10000 cases it should be < 50MB
        expect(diff).toBeLessThan(50 * 1024 * 1024);
      })
    );
  });

  test('runOLS memory is bounded for moderate inputs', () => {
    fc.assert(
      fc.property(fc.integer({ min: 10, max: 500 }), (n) => {
        const cases = Array.from({ length: n }, (_, i) => ({
          case_id: `case_${i}`,
          conviction: Math.round(Math.random()),
          sentence_months: Math.floor(Math.random() * 120),
          days_to_disposition: Math.floor(Math.random() * 90),
          race_ethnicity: 'White',
          offense_severity: 'Misdemeanor',
          missing_fields: [],
        }));
        
        const before = process.memoryUsage().heapUsed;
        const result = runOLSRegression(cases as any, ['race_ethnicity']);
        const after = process.memoryUsage().heapUsed;
        
        const diff = after - before;
        // Memory should stay bounded
        expect(diff).toBeLessThan(30 * 1024 * 1024);
      })
    );
  });

  test('runTTest memory is bounded', () => {
    fc.assert(
      fc.property(
        fc.array(fc.integer({ min: 0, max: 100 }), { minLength: 10, maxLength: 100 }),
        fc.array(fc.integer({ min: 0, max: 100 }), { minLength: 10, maxLength: 100 }),
        (group1, group2) => {
          const before = process.memoryUsage().heapUsed;
          const result = runTTest(group1, group2);
          const after = process.memoryUsage().heapUsed;
          
          const diff = after - before;
          expect(diff).toBeLessThan(20 * 1024 * 1024);
        }
      )
    );
  });
});