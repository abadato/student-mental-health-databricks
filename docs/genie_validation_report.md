# Genie AI-Assisted Analytics — Configuration and Validation Report

## 1. Project Overview

**Project:** International Student Mental Health — End-to-End Analytics with Databricks

**Platform:** Databricks Genie

**Validation date:** December 1, 2026

**Analytical population:** 268 eligible students

The objective of this project phase was to implement and evaluate an AI-assisted natural-language analytics solution using Databricks Genie, supported by a structured SQL-based data pipeline and validated analytical views.

The implementation focused on SQL correctness, numerical accuracy, semantic consistency, responsible statistical interpretation, and recognition of analytical limitations.

## 2. Data Architecture

The Genie agent was integrated into an existing Medallion Architecture:

- Bronze: 286 raw records.
- Silver: 286 transformed and quality-flagged records.
- Gold: 268 eligible analytical records.
- Aggregated Gold layer: six analytical views.
- Genie: natural-language access to aggregated analytical statistics.

The analytical population consisted of 201 international students and 67 domestic students.

Eighteen incomplete records were retained in the underlying data pipeline but excluded from the primary analytical population.

## 3. Connected Analytical Resources

The Genie agent was configured to use six aggregated Gold-layer views within the `workspace.student_mental_health` schema.

| View | Analytical purpose |
|---|---|
| `gold_overall_kpis` | Overall population statistics |
| `gold_student_type_comparison` | International and domestic student comparisons |
| `gold_length_of_stay_analysis` | Length-of-stay analysis |
| `gold_correlation_analysis` | Pearson correlation analysis |
| `gold_support_analysis` | Support response comparisons |
| `gold_demographic_profiles` | Demographic and regional analysis |

Raw and individual-level tables were excluded from the connected Genie resources to reduce unnecessary exposure of student-level information.

This resource configuration does not replace database-level access controls.

## 4. Genie Configuration

The configuration included:

- Selection of six aggregated analytical views.
- Definition of general analytical instructions.
- Review of relevant table and column metadata.
- Development of six curated natural-language and SQL examples.
- Testing of generated SQL against established analytical results.
- Identification and correction of semantic SQL errors.

The general instructions emphasized correct population selection, appropriate aggregation, consistent denominators, descriptive statistical interpretation, and recognition of unsupported analytical requests.

## 5. Curated SQL Examples

Six curated SQL examples were developed to guide natural-language query generation.

| Example | Analytical task |
|---|---|
| 01 | Regional demographic analysis |
| 02 | Length-of-stay analysis |
| 03 | Overall population KPIs |
| 04 | International vs. domestic comparison |
| 05 | Pearson correlation analysis |
| 06 | Support response analysis |

The examples were designed to use precomputed analytical statistics rather than unnecessarily recalculating results from individual-level records.

The SQL examples are documented in:

`sql/07_genie_example_queries.sql`

The general analytical instructions are documented in:

`docs/genie_instructions.md`

## 6. Identification and Correction of AI-Generated SQL Errors

### 6.1 Regional Population Mismatch

During initial testing, Genie generated a regional analysis query that selected:

```sql
international_students AS students
```

However, the regional mean scores in the selected Gold view represented all eligible students within each region, including both international and domestic students.

This resulted in an inconsistency between the reported population counts and the population underlying the mean scores.

For example, the Japan category contained:

- 2 international students.
- 67 domestic students.
- 69 eligible students in total.

The initial query reported only two students alongside mean scores calculated across all 69 students.

### 6.2 Corrective Action

The SQL query was corrected to use:

```sql
total_students AS students
```

The revised query was:

```sql
SELECT
    demographic_category AS region,
    total_students AS students,
    ROUND(avg_depression_score, 2) AS avg_depression_score,
    ROUND(avg_social_connectedness, 2) AS avg_social_connectedness,
    ROUND(avg_acculturative_stress, 2) AS avg_acculturative_stress
FROM workspace.student_mental_health.gold_demographic_profiles
WHERE demographic_dimension = 'Region'
ORDER BY students DESC;
```

The corrected regional distribution contained five categories and 268 eligible students.

The curated example and general instructions were updated to prevent similar population mismatches.

### 6.3 Additional Methodological Improvements

Other improvements included:

- Adding sample sizes and measures of variability to descriptive comparison examples.
- Preserving the correct ordering of length-of-stay categories.
- Preventing inappropriate aggregation of precomputed means and correlations.
- Clarifying denominators for support response percentages.
- Avoiding unverified measurement units and questionnaire definitions.
- Distinguishing descriptive associations from causal relationships.

## 7. Manual Validation Methodology

Following configuration, six focused natural-language validation questions were submitted to Genie.

The questions differed from the curated examples and evaluated whether Genie could apply the configured analytical rules to related tasks.

The evaluation criteria included:

- Appropriate analytical data source selection.
- Correct population definition.
- Numerical accuracy.
- Correct aggregation and comparison logic.
- Appropriate statistical interpretation.
- Recognition of limitations in the available analytical views.

The expected answers were based on the previously established Gold-layer reference results.

## 8. Final Manual Validation Results

| Test | Analytical task | Expected result | Status |
|---|---|---|---|
| 01 | Overall aggregation | Mean depression score: 8.19 | PASS |
| 02 | Group comparison | International: 75.56; Domestic: 62.84; Difference: 12.72 | PASS |
| 03 | Regional population consistency | Japan: 69 students; Mean depression: 8.58 | PASS |
| 04 | Correlation interpretation | International depression–social connectedness correlation: −0.5368 | PASS |
| 05 | Support response comparison | Friends: largest mean depression difference of 1.69 points | PASS |
| 06 | Analytical limitations | Recognition that international-only regional means are not fully available | PASS |

### 8.1 Validation Summary

| Metric | Result |
|---|---:|
| Manual validation questions | 6 |
| Passed | 6 |
| Failed | 0 |
| Manual test pass rate | 100% |

All six focused manual validation tests were reported as passed by the project author.

### 8.2 Automated Benchmark Status

The initial Databricks-generated benchmark evaluation reported three successful tests out of four, corresponding to a 75% pass rate.

Subsequent configuration improvements and manual validation were conducted.

The original automated benchmark suite has not been confirmed as rerun. Consequently, its initial score and the final manual validation score represent separate evaluations and should not be directly compared as a measured improvement in benchmark accuracy.

## 9. Responsible AI and Data Governance

The implementation incorporated several responsible AI principles:

- Restriction of connected resources to aggregated analytical views.
- Human review of AI-generated SQL.
- Comparison against established numerical reference results.
- Identification and correction of semantic inconsistencies.
- Avoidance of unsupported causal and statistical significance claims.
- Recognition of questions that cannot be answered using the available data.

The Genie agent was intended as an analytical assistance tool rather than an autonomous decision-making or clinical assessment system.

## 10. Limitations

The evaluation was conducted on a small, project-specific set of analytical questions.

A 100% manual test pass rate does not establish general AI accuracy or guarantee correct responses to unseen questions.

The validation questions were related to the configured analytical examples and therefore do not constitute a fully independent held-out evaluation dataset.

Other limitations include:

- The original questionnaire definitions and certain measurement units require further verification.
- Statistical comparisons are descriptive and do not establish causal relationships.
- Statistical significance was not evaluated in this project phase.
- Some demographic groups have relatively small sample sizes.
- International-only regional mean scores are not fully available in the connected aggregated views.
- Comprehensive database access-control and disclosure-risk testing was outside the scope of the manual validation.
- Dataset licensing and redistribution permissions require verification before publication.

## 11. Reproducibility

The AI-assisted analytics configuration is supported by the following project files:

| File | Purpose |
|---|---|
| `sql/05_gold_analytical_views.sql` | Creation of analytical Gold views |
| `sql/06_gold_validation.sql` | Gold-layer validation |
| `sql/07_genie_example_queries.sql` | Curated Genie SQL examples |
| `docs/genie_instructions.md` | General analytical instructions |
| `docs/genie_validation_report.md` | AI-assisted analytics configuration and validation |

Reproduction requires access to a compatible Databricks environment, the underlying dataset, and the configured analytical views.

## 12. Conclusion

This project phase demonstrated the integration of generative AI with a structured cloud-based analytical architecture.

The implementation combined SQL-based data engineering, aggregated analytical views, natural-language query generation, human-in-the-loop validation, and responsible statistical interpretation.

The identification and correction of a regional population mismatch demonstrated the importance of semantic validation beyond successful SQL execution.

All six final focused manual validation tests passed, supporting the suitability of the configured Genie agent for the evaluated analytical tasks within the defined project scope.