# Gold Layer — Analytical Validation Report

## 1. Overview

**Project:** International Student Mental Health Analytics  
**Platform:** Databricks SQL  
**Architecture:** Bronze–Silver–Gold (Medallion Architecture)  
**Validation script:** `sql/06_gold_validation.sql`  
**Catalog:** `workspace`  
**Schema:** `student_mental_health`

### Objective

The objective of Gold-layer validation is to assess the structural integrity, record-level consistency, aggregation accuracy and numerical consistency of the analytical views developed for downstream business intelligence and dashboard reporting.

## 2. Gold-Layer Architecture

The Gold layer consists of one analytical base view and six aggregated analytical views.

| Analytical view | Expected rows |
|---|---:|
| gold_students_eligible | 268 |
| gold_overall_kpis | 1 |
| gold_student_type_comparison | 2 |
| gold_length_of_stay_analysis | 4 |
| gold_correlation_analysis | 3 |
| gold_support_analysis | 6 |
| gold_demographic_profiles | 9 |

All seven objects are implemented as SQL views.

## 3. Structural Validation

The information schema was queried to verify the existence, location and object type of the Gold analytical views.

All seven expected views were identified within the designated catalog and schema.

Expected row counts were subsequently compared with actual row counts.

**Result:** All seven row-count checks passed.

## 4. Cross-Layer Record Reconciliation

Record counts and unique record identifiers were compared across the Bronze, Silver and Gold layers.

| Metric | Result |
|---|---:|
| Bronze records | 286 |
| Bronze unique IDs | 286 |
| Silver records | 286 |
| Silver unique IDs | 286 |
| Eligible Silver records | 268 |
| Ineligible Silver records | 18 |
| Gold records | 268 |
| Gold unique IDs | 268 |
| Analytical retention | 93.71% |

All 286 original records were retained in the Silver layer. Eighteen incomplete records were excluded from the Gold analytical population according to the defined eligibility criteria.

Bidirectional record-level reconciliation was implemented using LEFT ANTI JOIN operations.

| Validation direction | Unmatched records |
|---|---:|
| Bronze to Silver | 0 |
| Silver to Bronze | 0 |
| Eligible Silver to Gold | 0 |
| Gold to Eligible Silver | 0 |

**Result:** All four record-level integrity checks passed.

## 5. Aggregation Consistency

Aggregated student counts were compared against dynamically calculated reference populations.

Percentage distributions were validated using an absolute tolerance of 0.05 percentage points to accommodate rounding differences.

| Validation category | Count checks | Percentage checks |
|---|---:|---:|
| Overall KPIs | 1 | N/A |
| Student type comparison | 1 | 1 |
| Length of stay | 1 | 1 |
| Support sources | 3 | 3 |
| Demographic dimensions | 3 | 3 |
| Total | 9 | 8 |

The length-of-stay analysis was validated against the international student population (n = 201). Other aggregated views were validated against the overall analytical population (n = 268).

**Result:** All nine count checks and eight applicable percentage checks passed.

## 6. Numerical Consistency

Weighted means were reconstructed from aggregated subgroup statistics and compared with reference means calculated directly from student-level data.

The validation covered three numerical indicators:

- Depression score
- Social connectedness score
- Acculturative stress score

An absolute tolerance of 0.01 score points was applied to accommodate rounding differences.

| Validation check | Depression difference | Social difference | Stress difference |
|---|---:|---:|---:|
| Academic level | 0.002612 | 0.001903 | 0.001269 |
| Gender | 0.001343 | 0.000672 | 0.002313 |
| Region | 0.001903 | 0.000187 | 0.001604 |
| Length of stay | 0.001393 | 0.002587 | 0.000697 |
| Overall KPIs | 0.003433 | 0.003881 | 0.000597 |
| Student type | 0.004067 | 0.001119 | 0.000597 |
| Friends | 0.003731 | 0.002985 | 0.001045 |
| Parents | 0.000187 | 0.002127 | 0.000522 |
| Partner | 0.003731 | 0.003507 | 0.002724 |

The maximum observed absolute difference was 0.004067 score points.

**Result:** All 27 numerical comparisons passed.

## 7. Validation Summary

| Validation category | Result |
|---|---|
| Gold view existence | 7/7 views verified |
| Expected row counts | 7/7 passed |
| Cross-layer count reconciliation | Passed |
| Record-level integrity | 4/4 passed |
| Aggregated student counts | 9/9 passed |
| Percentage distributions | 8/8 passed |
| Numerical consistency | 27/27 passed |

All planned technical validation checks passed within the defined scope.

## 8. SQL Techniques and Quality Assurance Methods

The validation workflow demonstrates the application of:

- Information schema and database metadata inspection
- Common table expressions (CTEs)
- Conditional aggregation
- UNION ALL operations
- CROSS JOIN for consolidated validation metrics
- Bidirectional LEFT ANTI JOIN for record reconciliation
- INNER JOIN for population-specific comparisons
- Weighted aggregation
- Numerical tolerance checks
- Automated PASS/FAIL classification
- Dataset-specific regression checks and dynamic reconciliation

## 9. Limitations

The validation results establish technical consistency within the defined scope but do not guarantee complete analytical or methodological validity.

- Expected row counts are specific to the current dataset snapshot.
- Reconstructed means do not independently validate every subgroup statistic, standard deviation, median or correlation coefficient.
- Analytical eligibility is based on the defined key-variable completeness criteria.
- The original questionnaire documentation and dataset licensing require further verification.
- Regional category expansions and the interpretation of binary support responses remain provisional.
- The impact of excluding incomplete records has not been formally evaluated.
- Descriptive associations do not establish causality or statistical significance.
- Unequal subgroup sizes and potential confounding variables require cautious interpretation.

## 10. Conclusion

The Gold analytical layer successfully passed the planned structural, record-level, aggregation and numerical consistency checks.

The validated analytical views provide a technically consistent foundation for downstream dashboard development and exploratory business intelligence reporting.

The next project phase focuses on developing an interactive Databricks AI/BI dashboard using the Gold analytical layer.