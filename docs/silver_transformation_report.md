# Silver Layer Transformation Report

## 1. Overview

This report documents the transformation of raw student mental health data into a structured, cleaned and validated Delta table using Databricks SQL.

The Silver layer provides a reproducible foundation for downstream analytical views, statistical analysis and interactive dashboards.

**Platform:** Databricks SQL

**Storage format:** Delta Lake

**Source table:** `workspace.student_mental_health.bronze_students_raw`

**Target table:** `workspace.student_mental_health.silver_students_cleaned`

**Implementation script:** `sql/04_silver_transformations.sql`

## 2. Transformation Objectives

The Silver-layer transformation was designed to:

- Convert selected numerical variables into appropriate data types.
- Standardise categorical labels.
- Encode binary responses consistently.
- Normalise missing values.
- Implement record-level data quality indicators.
- Establish analytical eligibility criteria.
- Preserve all original records and maintain data traceability.
- Provide a structured dataset for Gold-layer analytics.

## 3. Dataset Structure

| Metric | Bronze | Silver |
|---|---:|---:|
| Total records | 286 | 286 |
| Total columns | 52 | 17 |
| Unique record identifiers | 286 | 286 |
| Missing record identifiers | 0 | 0 |
| Record retention | — | 100% |

The Silver table contains selected analytical variables and derived quality indicators. The remaining original variables are preserved in the Bronze table.

## 4. Transformation Rules

### 4.1. Numerical Transformations

Selected numerical variables were converted from STRING to INT using `TRIM()`, `NULLIF()` and `TRY_CAST()`.

| Bronze column | Silver column | Target type |
|---|---|---|
| `index` | `record_id` | STRING |
| `age` | `age` | INT |
| `stay` | `length_of_stay` | INT |
| `todep` | `depression_score` | INT |
| `tosc` | `social_connectedness_score` | INT |
| `toas` | `acculturative_stress_score` | INT |

The record identifier was retained as STRING because it serves an identification rather than a numerical analytical purpose.

### 4.2. Categorical Standardisation

Categorical labels were standardised using SQL CASE expressions.

| Variable | Original value | Standardised value |
|---|---|---|
| Student type | Inter | International |
| Student type | Dom | Domestic |
| Academic level | Under | Undergraduate |
| Academic level | Grad | Graduate |
| Region | SEA | Southeast Asia |
| Region | EA | East Asia |
| Region | SA | South Asia |
| Region | JAP | Japan |
| Region | Others | Others |

Leading and trailing spaces were removed, and empty strings were converted to NULL.

Unexpected non-empty categorical values were preserved rather than silently discarded.

The expanded labels remain provisional pending verification against the original dataset documentation.

### 4.3. Binary Variable Encoding

Three previously validated binary variables were converted into numerical indicators.

| Bronze column | Silver column |
|---|---|
| `partner_bi` | `partner_support` |
| `friends_bi` | `friends_support` |
| `parents_bi` | `parents_support` |

The following encoding rules were applied:

| Original value | Transformed value |
|---|---:|
| Yes | 1 |
| No | 0 |
| Missing or empty | NULL |
| Unexpected value | NULL |

Invalid and missing responses were not treated as negative responses.

Original values remain available in the Bronze table.

### 4.4. Missing-Value Treatment

Missing values were preserved rather than imputed.

Empty strings were normalised to NULL in the selected analytical variables. No statistical imputation was performed because the underlying missingness mechanism and the origin of the incomplete records remain unverified.

## 5. Data Quality and Analytical Eligibility

Four derived quality indicators were introduced.

| Column | Data type | Description |
|---|---|---|
| `missing_key_variables` | INT | Number of missing primary analytical variables |
| `invalid_binary_values` | INT | Number of invalid entries across the three selected binary variables |
| `record_status` | STRING | Complete or Incomplete |
| `is_analysis_eligible` | BOOLEAN | Eligibility for primary analysis |

Analytical eligibility was defined by completeness across seven primary variables:

- Student type
- Age
- Gender
- Length of stay
- Depression score
- Social connectedness score
- Acculturative stress score

Records with no missing primary variables were classified as eligible.

### 5.1. Record Classification Results

| Record status | Eligible | Records | Percentage | Invalid binary entries |
|---|---|---:|---:|---:|
| Complete | TRUE | 268 | 93.71% | 0 |
| Incomplete | FALSE | 18 | 6.29% | 34 |
| Total | — | 286 | 100% | 34 |

All 286 records were retained in the Silver table.

The 18 incomplete records will be excluded from primary Gold-layer analytics but remain available for inspection and traceability.

## 6. Silver-Layer Validation

### 6.1. Record Integrity

| Validation metric | Result |
|---|---:|
| Total records | 286 |
| Unique record identifiers | 286 |
| Missing record identifiers | 0 |
| Eligible records | 268 |
| Excluded records | 18 |

### 6.2. Schema Validation

| Data type | Number of columns |
|---|---:|
| STRING | 6 |
| INT | 10 |
| BOOLEAN | 1 |
| Total | 17 |

### 6.3. Analytical Variable Completeness

All seven primary analytical variables contained zero missing values among the 268 eligible records after transformation.

The numerical conversions did not introduce unexpected NULL values within the eligible analytical sample.

### 6.4. Numerical Reconciliation

Minimum values, maximum values and rounded arithmetic means were compared between the Bronze and Silver layers using the same eligible analytical sample.

| Variable | Minimum | Maximum | Bronze mean | Silver mean |
|---|---:|---:|---:|---:|
| Age | 17 | 31 | 20.87 | 20.87 |
| Length of stay | 1 | 10 | 2.15 | 2.15 |
| Depression score | 0 | 25 | 8.19 | 8.19 |
| Social connectedness score | 8 | 48 | 37.47 | 37.47 |
| Acculturative stress score | 36 | 145 | 72.38 | 72.38 |

All compared summary statistics matched between the two layers.

### 6.5. Categorical Reconciliation

Categorical frequencies were preserved following label standardisation.

| Variable | Category | Count | Percentage |
|---|---|---:|---:|
| Student type | International | 201 | 75.00% |
| Student type | Domestic | 67 | 25.00% |
| Gender | Female | 170 | 63.43% |
| Gender | Male | 98 | 36.57% |
| Academic level | Undergraduate | 247 | 92.16% |
| Academic level | Graduate | 21 | 7.84% |
| Region | Southeast Asia | 122 | 45.52% |
| Region | Japan | 69 | 25.75% |
| Region | East Asia | 48 | 17.91% |
| Region | South Asia | 18 | 6.72% |
| Region | Others | 11 | 4.10% |

### 6.6. Binary Reconciliation

| Variable | Yes (1) | No (0) | Missing | Invalid |
|---|---:|---:|---:|---:|
| Friends support | 128 | 140 | 0 | 0 |
| Parents support | 137 | 131 | 0 | 0 |
| Partner support | 145 | 123 | 0 | 0 |

All binary response frequencies matched the original Bronze-layer frequencies among eligible records.

### 6.7. Validation Summary

| Validation check | Status |
|---|---|
| Initial record classification | Passed |
| Record retention and identifier uniqueness | Passed |
| Column count and aggregate data types | Passed |
| Analytical variable completeness | Passed |
| Numerical summary statistics | Passed |
| Categorical frequencies | Passed |
| Binary response frequencies | Passed |

All seven planned Silver-layer validation checks passed within the defined analytical scope.

## 7. Technical Implementation

The transformation pipeline was implemented using Databricks SQL and Delta Lake.

Key SQL techniques included:

- Common Table Expressions (CTEs)
- CASE expressions
- TRY_CAST for numerical conversion
- NULLIF for missing-value normalisation
- TRIM and LOWER for string standardisation
- COUNT_IF for conditional aggregation
- UNION ALL for cross-layer comparisons
- Window functions for dynamic percentage calculations
- CREATE OR REPLACE TABLE for repeatable table creation

The transformation script can be rerun to recreate the Silver table without modifying the original Bronze source table.

## 8. Limitations

- Original questionnaire documentation and theoretical measurement scales remain unverified.
- Regional label expansions and the precise interpretation of support-seeking variables remain provisional.
- Dataset provenance and licensing require further confirmation.
- The Silver table contains selected analytical variables rather than all original questionnaire items.
- Analytical eligibility is primarily based on completeness, not comprehensive questionnaire validity.
- Aggregate reconciliation does not establish exact record-level equality between Bronze and Silver.
- The underlying cause of the 18 incomplete records remains unknown.
- The potential impact of excluding incomplete records on statistical inference has not been evaluated.

## 9. Conclusion

The Silver-layer pipeline successfully transformed the raw Bronze dataset into a structured Delta table containing 286 records and 17 columns.

All original records were retained, while 268 records were classified as eligible for primary analysis. Numerical summary statistics, categorical frequencies and binary response distributions were preserved during transformation.

The validated Silver table provides a foundation for Gold-layer analytical views, group comparisons, descriptive statistics and dashboard development within the documented analytical scope.