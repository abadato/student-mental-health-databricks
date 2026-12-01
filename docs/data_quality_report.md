# Data Quality Assessment Report

## 1. Overview

This report documents the data quality assessment of the International Student Mental Health dataset before transformation from the Bronze to the Silver layer in Databricks.

The assessment focuses on data completeness, record uniqueness, ingestion integrity, numerical validity, categorical consistency and binary variable encoding.

**Source table:** `workspace.student_mental_health.bronze_students_raw`

**Platform:** Databricks SQL

**Validation script:** `sql/03_data_quality_checks.sql`

## 2. Dataset Overview

| Metric | Result |
|---|---:|
| Total records | 286 |
| Total columns | 52 |
| Original dataset columns | 51 |
| Databricks-generated columns | 1 |
| Records eligible for primary analysis | 268 |
| Incomplete records | 18 |
| Incomplete record rate | 6.29% |

All original variables were initially ingested as STRING to preserve the source data before applying transformations.

## 3. Data Integrity and Uniqueness

| Quality check | Result |
|---|---:|
| Rescued records | 0 |
| Exact duplicate records | 0 |
| Non-null indices | 286 |
| Unique indices | 286 |
| Missing indices | 0 |
| Duplicate indices | 0 |

No rescued records or exact duplicate rows were detected during the assessment.

The index column is complete and unique and can therefore be retained as a record identifier. Its status as an original participant identifier has not been independently verified.

## 4. Missing-Value Analysis

Seven key analytical variables were assessed for missing values.

| Variable | Description | Missing values | Missing rate |
|---|---|---:|---:|
| `inter_dom` | Student type | 18 | 6.29% |
| `age` | Age | 18 | 6.29% |
| `gender` | Gender | 18 | 6.29% |
| `stay` | Length of stay | 18 | 6.29% |
| `todep` | Depression score | 18 | 6.29% |
| `tosc` | Social connectedness score | 18 | 6.29% |
| `toas` | Acculturative stress score | 18 | 6.29% |

### 4.1. Missing-Value Patterns

Further investigation confirmed that missing values are concentrated in the same 18 records.

| Missing key variables per record | Number of records | Percentage |
|---:|---:|---:|
| 0 | 268 | 93.71% |
| 7 | 18 | 6.29% |

No records exhibited partial missingness across these seven variables.

### 4.2. Incomplete Records

The 18 incomplete records were inspected separately. Although all seven primary analytical variables were missing, some other variables contained values.

Unexpected numerical entries were also identified in several binary support-seeking variables.

The origin of these anomalies could not be established conclusively. Therefore, the records will be preserved and flagged rather than permanently deleted.

## 5. Numerical Data Validation

Numerical variables were assessed using `TRY_CAST()` to identify conversion errors and inspect observed value ranges.

| Variable | Minimum | Maximum | Conversion errors |
|---|---:|---:|---:|
| Age (`age`) | 17 | 31 | 0 |
| Length of stay (`stay`) | 1 | 10 | 0 |
| Depression (`todep`) | 0 | 25 | 0 |
| Social connectedness (`tosc`) | 8 | 48 | 0 |
| Acculturative stress (`toas`) | 36 | 145 | 0 |

All non-missing values passed the integer conversion checks.

The observed ranges appear plausible. However, theoretical measurement limits and intended data types require confirmation against the original questionnaire documentation.

## 6. Categorical Data Validation

Four primary categorical variables were assessed for consistency.

| Variable | Observed categories | Missing records |
|---|---|---:|
| `inter_dom` | Inter, Dom | 18 |
| `gender` | Female, Male | 18 |
| `academic` | Under, Grad | 18 |
| `region` | SEA, JAP, EA, SA, Others | 18 |

No unexpected category labels were identified in these four variables.

Abbreviated labels may be expanded in the Silver layer to improve readability, subject to confirmation of their original definitions.

## 7. Binary Variable Validation

Three binary support-seeking variables were investigated:

- `partner_bi`
- `friends_bi`
- `parents_bi`

An initial validation assumed numerical encoding using 0 and 1. This assumption was rejected after inspecting the observed values.

Further investigation established that the variables use Yes/No encoding within the 268 records eligible for primary analysis.

The validation rule was subsequently revised.

| Record status | Total records | Invalid partner | Invalid friends | Invalid parents |
|---|---:|---:|---:|---:|
| Incomplete | 18 | 15 | 15 | 4 |
| Primary analysis eligible | 268 | 0 | 0 | 0 |

The revised validation confirmed that unexpected values in these three variables are confined to the incomplete records.

This iterative process demonstrates the importance of investigating actual data encoding before defining validation and transformation rules.

## 8. Proposed Data Cleaning Strategy

The project follows a Bronze–Silver–Gold architecture.

| Layer | Proposed treatment | Records |
|---|---|---:|
| Bronze | Preserve original ingested data | 286 |
| Silver | Apply transformations and introduce data quality flags | 286 |
| Gold | Include records eligible for primary analysis | 268 |

The proposed Silver transformations include:

- Convert selected numerical variables from STRING to appropriate numerical data types.
- Standardise categorical labels where their meanings are established.
- Normalise empty strings to NULL.
- Convert validated Yes/No variables into numerical indicators where appropriate.
- Preserve missing values rather than applying unsupported imputation.
- Introduce record-level data quality and analytical eligibility flags.
- Retain all original records to support traceability.

The 18 incomplete records will be excluded from the primary Gold-layer analysis but preserved in the Bronze and Silver layers.

## 9. Limitations

- Original questionnaire documentation and theoretical measurement scales have not yet been verified.
- Dataset provenance and licensing require further confirmation.
- The assessment focuses on selected primary analytical variables rather than all questionnaire items.
- The remaining binary variables require additional validation before analytical use.
- The underlying cause of the incomplete records and anomalous entries remains unknown.
- The potential impact of excluding incomplete records on statistical inference has not been evaluated.

## 10. Conclusion

The Bronze-layer data quality assessment identified 268 records with complete information across the seven primary analytical variables.

No ingestion rescue errors, exact duplicate rows or missing record identifiers were detected. Selected numerical variables passed conversion checks, and primary categorical variables exhibited consistent observed labels.

Eighteen incomplete records were identified, representing 6.29% of the dataset. These records will be preserved and flagged to ensure transparency and reproducibility.

The dataset is ready for controlled Silver-layer transformations within the documented validation scope.