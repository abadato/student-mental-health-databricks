# Dashboard Development and Validation Report

## 1. Overview

**Project:** International Student Mental Health – End-to-End Analytics with Databricks

**Dashboard:** International Student Mental Health Analytics

**Platform:** Databricks AI/BI Dashboards

**Compute:** Serverless SQL Warehouse

**Development status:** Completed, published and functionally validated

The dashboard provides an interactive analytical interface for exploring student demographics, mental health indicators, length-of-stay patterns and support responses.

It represents the presentation layer of a Bronze–Silver–Gold data architecture implemented in Databricks using SQL and Delta Lake.

## 2. Dashboard Objectives

The dashboard was developed to:

- Communicate key analytical findings through accessible visualizations.
- Compare international and domestic student populations.
- Explore relationships between mental health indicators.
- Investigate length-of-stay patterns among international students.
- Examine support responses and demographic differences.
- Enable interactive exploration through dashboard filters.
- Demonstrate a reproducible cloud-based analytics workflow.

## 3. Data Architecture

The dashboard is connected to seven analytical views within the `workspace.student_mental_health` schema.

| Dashboard dataset | Gold-layer view | Records |
|---|---|---:|
| Students | gold_students_eligible | 268 |
| Overall KPIs | gold_overall_kpis | 1 |
| Student Comparison | gold_student_type_comparison | 2 |
| Length of Stay | gold_length_of_stay_analysis | 4 |
| Correlations | gold_correlation_analysis | 3 |
| Support Responses | gold_support_analysis | 6 |
| Demographics | gold_demographic_profiles | 9 |

The dashboard uses both student-level analytical data and pre-aggregated statistical summaries.

Separating data transformation, analytical aggregation and visualization supports maintainability and reproducibility.

## 4. Dashboard Structure

The dashboard consists of six analytical pages.

### 4.1. Executive Overview

Provides a high-level summary of the analytical population and key mental health indicators.

Components:

- Nine KPI cards
- Student type distribution
- Gender distribution
- Academic level distribution
- Regional distribution
- Data quality and analytical scope note

Key reference indicators:

| Indicator | Value |
|---|---:|
| Total students | 268 |
| International students | 201 |
| Domestic students | 67 |
| International student share | 75% |
| Mean age | 20.87 |
| Mean length of stay | 2.15 |
| Mean depression score | 8.19 |
| Mean social connectedness | 37.47 |
| Mean acculturative stress | 72.38 |

### 4.2. Student Comparison

Compares international and domestic students across three mental health indicators:

- Depression scores
- Social connectedness
- Acculturative stress

The page contains three comparative bar charts, a descriptive statistics table and methodological limitations.

### 4.3. Length of Stay

Examines length-of-stay patterns among international students (N = 201).

The analysis uses four length-of-stay categories:

| Length-of-stay group | Students |
|---|---:|
| 1 | 95 |
| 2 | 39 |
| 3 | 46 |
| 4+ | 21 |

The page contains one population distribution chart and three line charts displaying group-level mean mental health indicators.

The line charts represent cross-sectional group comparisons rather than longitudinal changes.

### 4.4. Correlation Analysis

Explores linear associations between numerical variables through four scatter plots:

- Social connectedness and depression
- Acculturative stress and depression
- Acculturative stress and social connectedness
- Length of stay and depression

A Pearson correlation table presents precomputed coefficients for the full sample, international students and domestic students.

An interactive Student type filter enables subgroup exploration in the scatter plots.

### 4.5. Support Responses

Examines binary responses associated with three support sources:

- Friends
- Parents
- Partner

The page contains four grouped bar charts displaying response distributions and mean mental health indicators, together with a descriptive statistics table.

An interactive Support source filter enables focused exploration of individual support sources.

### 4.6. Demographic Profiles

Examines mental health indicators across three demographic dimensions:

- Gender
- Academic level
- Region

Nine bar charts present combinations of the three demographic dimensions and three mental health indicators.

A descriptive statistics table provides additional information about subgroup sizes, student composition and analytical outcomes.

The Demographic dimension filter applies to the descriptive statistics table while preserving the visibility of the nine charts.

## 5. Dashboard Component Inventory

| Component | Quantity |
|---|---:|
| Dashboard pages | 6 |
| Connected analytical datasets | 7 |
| KPI cards | 9 |
| Charts | 28 |
| Descriptive and correlation tables | 4 |
| Interactive filter widgets | 3 |
| Methodological notes | 6 |

## 6. Interactive Filter Architecture

Interactive filters were configured according to the structure and analytical granularity of the underlying datasets.

| Filter | Dashboard page | Affected components |
|---|---|---|
| Student type | Correlation Analysis | Four scatter plots |
| Support source | Support Responses | Four charts and descriptive statistics table |
| Demographic dimension | Demographic Profiles | Descriptive statistics table |

All filters support an unrestricted default selection.

The Student type filter operates on student-level analytical records. The remaining filters select existing aggregated summaries.

Precomputed statistics are not dynamically recalculated when unrelated filters are applied.

## 7. Dashboard Design Principles

The dashboard follows consistent visualization and reporting principles:

- Consistent category colors across related visualizations
- Clear chart titles and descriptive axis labels
- Appropriate numerical precision
- Logical grouping of analytical components
- Separation of executive indicators and detailed analytical results
- Explicit methodological notes and limitations
- Interactive filtering aligned with dataset granularity

## 8. Validation and Quality Assurance

Dashboard validation was performed in both editing and published viewing modes.

Validation included:

- Verification of all six dashboard pages
- Comparison of executive KPIs with Gold-layer reference values
- Verification of chart and table rendering
- Testing of all three interactive filters
- Verification of default filter selections
- Review of methodological notes
- Review of visualization formatting and consistency
- Checks for SQL execution and warehouse errors

All nine final layout checks and thirteen published-dashboard acceptance checks were reported as passed during manual testing.

This validation establishes functionality under the current development account. It does not constitute independent testing under other user accounts.

## 9. Dashboard Publication and Export

The dashboard was published within the Databricks environment and exported as a reusable JSON definition.

Exported file:

`dashboards/student_mental_health_dashboard.lvdash.json`

The exported definition preserves the dashboard configuration, including dataset queries, page layouts, visualization specifications and interactive filters.

The JSON definition does not independently recreate the underlying analytical tables and views.

Public distribution of the dashboard and its exported definition remains subject to a review of dataset publication rights, sensitive information and access permissions.

## 10. Reproducibility

To reproduce the dashboard in another compatible Databricks workspace:

1. Create the required schema and managed volume.
2. Obtain the original dataset through an authorized source.
3. Execute the Bronze ingestion SQL script.
4. Perform the documented data quality checks.
5. Execute the Silver transformation SQL script.
6. Create the Gold analytical views.
7. Execute the Gold validation SQL script.
8. Import the exported dashboard definition.
9. Configure the appropriate SQL warehouse and dataset references.
10. Validate the dashboard and its interactive functionality.

Catalog names, schema names, file paths and workspace-specific settings may require adjustment.

## 11. Limitations and Responsible Data Analysis

The following limitations apply:

- The analysis is descriptive and exploratory.
- Statistical significance and confidence intervals have not been evaluated.
- Correlations do not establish causal relationships.
- Unequal subgroup sizes may influence comparisons.
- Potential confounding variables have not been controlled.
- Length-of-stay comparisons represent cross-sectional group averages.
- Original questionnaire definitions and measurement units require further verification.
- Eighteen records were excluded from the analytical population because of missing key variables.
- The impact of these exclusions on the analytical findings has not been independently evaluated.
- Dataset licensing and public redistribution permissions require verification.
- Student-level mental health information requires appropriate privacy safeguards.
- Dashboard sharing permissions require a final review before external distribution.

## 12. Conclusion

The dashboard completes the visualization and reporting layer of the Databricks analytics pipeline.

It integrates structured SQL transformations, analytical views, descriptive statistics, interactive visualizations and documented quality assurance within a cloud-based analytics environment.

The project demonstrates practical capabilities in data engineering, SQL analytics, data visualization, statistical interpretation and reproducible analytical workflows.