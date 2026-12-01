# International Student Mental Health — End-to-End Analytics with Databricks

An end-to-end cloud analytics project combining SQL-based data engineering, Medallion Architecture, data quality validation, interactive business intelligence, and generative AI-assisted analytics using Databricks.

## Project Highlights

| Component | Implementation |
|---|---|
| Cloud analytics platform | Databricks |
| Data storage | Delta Lake and Unity Catalog managed volume |
| Data architecture | Bronze–Silver–Gold |
| Raw imported records | 286 |
| Eligible analytical records | 268 |
| Analytical retention rate | 93.71% |
| Analytical views | 7 |
| Interactive dashboard | 6 pages, 28 charts, 9 KPIs |
| Generative AI integration | Databricks Genie |
| Focused manual AI validation | 6/6 tests passed |

## 1. Project Overview

This project implements an end-to-end analytical workflow for investigating mental health indicators among international and domestic university students.

The primary objective is to demonstrate how raw research data can be transformed into validated, structured, and interpretable analytical outputs using a modern cloud-based data platform.

The implementation covers:

- Cloud-based data ingestion and storage
- SQL-based data cleaning and transformation
- Data quality assessment and validation
- Medallion Architecture
- Analytical data modelling
- Exploratory and descriptive statistical analysis
- Interactive dashboard development
- Natural-language-to-SQL analytics
- Human-in-the-loop validation of AI-generated results
- Reproducible technical documentation

## 2. Research and Analytical Questions

The project investigates the following questions:

1. How do depression, social connectedness, and acculturative stress scores differ between international and domestic students?
2. How do mental health indicators differ across length-of-stay groups among international students?
3. What are the relationships between depression, social connectedness, and acculturative stress?
4. How do mental health indicators differ across help-seeking response categories?
5. How do demographic characteristics relate to the observed mental health indicators?
6. Can a generative AI analytics agent produce numerically and semantically correct answers using validated analytical views?

## 3. Technology Stack

| Technology | Application |
|---|---|
| Databricks | Cloud-based analytics environment |
| Databricks SQL | Data processing and analytical queries |
| Delta Lake | Structured table storage |
| Unity Catalog | Data organization and managed volume |
| Medallion Architecture | Layered data processing |
| Databricks AI/BI | Interactive dashboard development |
| Databricks Genie | Natural-language-to-SQL analytics |
| Mermaid | Architecture documentation |
| VS Code | SQL development and documentation |
| Git and GitHub | Version control and portfolio publication |

## 4. Project Architecture

```mermaid
flowchart TD
    A["Student Mental Health Survey CSV"]
    B["Databricks Managed Volume"]

    A --> B

    subgraph MA["Medallion Architecture"]
        C["Bronze Layer<br/>286 Records | 52 Columns"]
        D["Silver Layer<br/>286 Records | 17 Columns"]
        E["Gold Layer<br/>268 Eligible Students<br/>7 Analytical Views"]

        C -->|Data Quality Assessment| D
        D -->|Eligibility Filtering| E
    end

    B -->|CSV Ingestion| C

    E --> F["AI/BI Dashboard<br/>6 Pages | 28 Charts | 9 KPIs"]
    E --> G["Genie AI Analytics<br/>6 Aggregated Views<br/>6 of 6 Manual Tests Passed"]

    F -.-> H["GitHub Portfolio<br/>SQL | Documentation | Dashboard Definition"]
    G -.-> H

    style C fill:#CD7F32,stroke:#8B4513,color:#FFFFFF
    style D fill:#C0C0C0,stroke:#808080,color:#222222
    style E fill:#FFD700,stroke:#B8860B,color:#222222
    style F fill:#2563EB,stroke:#1D4ED8,color:#FFFFFF
    style G fill:#059669,stroke:#047857,color:#FFFFFF
```

Solid arrows represent data processing and analytical access. Dashed arrows represent documentation and portfolio publication.

Further details: [Architecture Documentation](docs/architecture.md).

## 5. Dataset

The working dataset was obtained through the Data Science Portfolio website and appears to derive from a published student mental health research dataset collected in Japan.

The dataset includes demographic information, depression scores, social connectedness, acculturative stress, and help-seeking responses.

| Population | Records |
|---|---:|
| Raw imported records | 286 |
| Incomplete records | 18 |
| Eligible analytical records | 268 |
| International students | 201 |
| Domestic students | 67 |

The raw dataset is not included in this repository because of privacy considerations and the need to verify the redistribution conditions of the intermediate CSV version.

See [Dataset Documentation](data/README.md) for provenance, research attribution, licensing considerations, and reproduction instructions.

## 6. Data Engineering and Medallion Architecture

### Bronze Layer — Raw Data

The original CSV was uploaded to a Databricks managed volume and ingested into a Delta Lake table.

- Preserved all 286 imported records.
- Retained original source variables.
- Initially stored source fields as strings.
- Preserved the original data for traceability.

Table: `bronze_students_raw`

### Silver Layer — Cleaned and Validated Data

SQL transformations were applied to create a structured analytical dataset.

The transformation process included:

- Missing-value assessment
- Numerical type conversion
- Categorical standardization
- Binary response encoding
- Record identifier validation
- Data quality flags
- Analytical eligibility classification

All 286 records were retained, including 18 incomplete records flagged as ineligible for the primary analysis.

Table: `silver_students_cleaned`

### Gold Layer — Analytical Data Model

Seven SQL views were created to support descriptive analytics and reporting.

| Analytical view | Purpose |
|---|---|
| `gold_students_eligible` | Eligible student-level analytical dataset |
| `gold_overall_kpis` | Overall population statistics |
| `gold_student_type_comparison` | International and domestic comparisons |
| `gold_length_of_stay_analysis` | Length-of-stay group comparisons |
| `gold_correlation_analysis` | Pearson correlation coefficients |
| `gold_support_analysis` | Help-seeking response comparisons |
| `gold_demographic_profiles` | Demographic and regional profiles |

## 7. Data Quality and Validation

Data quality assessment was incorporated throughout the analytical pipeline.

Validation procedures included:

- Record count reconciliation
- Record identifier uniqueness
- Missing-value assessment
- Numerical conversion checks
- Categorical value validation
- Binary response validation
- Cross-layer consistency checks
- Aggregated count and percentage checks
- Weighted mean consistency checks

Of the 286 imported records, 268 met the primary analytical eligibility criteria, corresponding to a retention rate of 93.71%.

The incomplete records were preserved in the underlying pipeline rather than permanently deleted.

Detailed documentation:

- [Data Quality Report](docs/data_quality_report.md)
- [Silver Transformation Report](docs/silver_transformation_report.md)
- [Gold Validation Report](docs/gold_validation_report.md)

## 8. Interactive AI/BI Dashboard

A six-page interactive Databricks dashboard was developed using the seven Gold-layer analytical views.

| Dashboard page | Analytical focus |
|---|---|
| Executive Overview | Population statistics and key indicators |
| Student Comparison | International and domestic student comparisons |
| Length of Stay | Mental health indicators across stay groups |
| Correlation Analysis | Relationships between numerical variables |
| Support Responses | Help-seeking response comparisons |
| Demographic Profiles | Gender, academic level, and regional comparisons |

The dashboard contains:

- 28 charts
- 9 KPI counters
- 4 descriptive statistical tables
- 3 interactive filters

The exported dashboard definition is included to support inspection and reproduction in a compatible Databricks environment.

[Dashboard Definition](dashboards/student_mental_health_dashboard.lvdash.json)

[Dashboard Documentation](docs/dashboard_report.md)

## 9. Selected Analytical Findings

### Overall Population

| Indicator | Result |
|---|---:|
| Eligible students | 268 |
| International students | 201 |
| Domestic students | 67 |
| International student share | 75% |
| Mean age | 20.87 |
| Mean depression score | 8.19 |
| Mean social connectedness score | 37.47 |
| Mean acculturative stress score | 72.38 |

### International and Domestic Student Comparison

| Indicator | International | Domestic |
|---|---:|---:|
| Sample size | 201 | 67 |
| Mean depression score | 8.04 | 8.61 |
| Mean social connectedness | 37.42 | 37.64 |
| Mean acculturative stress | 75.56 | 62.84 |

International students showed higher average acculturative stress scores, while average depression and social connectedness scores were relatively similar between the two groups.

### Correlation Analysis

| Variable relationship | Pearson correlation |
|---|---:|
| Depression and social connectedness | −0.5518 |
| Depression and acculturative stress | 0.3941 |
| Social connectedness and acculturative stress | −0.5559 |

The observed correlations indicate negative associations between social connectedness and both depression and acculturative stress, alongside a positive association between depression and acculturative stress.

All results are descriptive. Statistical significance and causal relationships have not been established.

## 10. Generative AI-Assisted Analytics with Genie

A dedicated Databricks Genie agent was configured to provide natural-language access to six aggregated Gold-layer analytical views.

The implementation included:

- Analytical resource selection
- Domain-specific analytical instructions
- Six curated natural-language and SQL examples
- Human review of AI-generated SQL
- Numerical and semantic validation
- Recognition of unsupported analytical requests

### Technical Challenge: Semantic Validation of AI-Generated SQL

During initial testing, Genie generated a regional analysis query that combined international-only student counts with mental health averages calculated across both international and domestic students.

For the Japan category, this resulted in a reported count of two international students alongside mean scores representing all 69 students in that category.

The issue was resolved by correcting the population denominator and updating the curated SQL example and analytical instructions.

This demonstrated that successful SQL execution alone does not guarantee analytically correct results.

### Final Manual Validation

| Validation task | Result |
|---|---|
| Overall aggregation | PASS |
| Group comparison | PASS |
| Regional population consistency | PASS |
| Correlation interpretation | PASS |
| Support response comparison | PASS |
| Analytical limitations | PASS |

**Final focused manual validation: 6/6 tests passed.**

The initial automated Databricks benchmark reported 3/4 successful tests. The final manual evaluation used a separate set of questions and should not be interpreted as a directly comparable improvement in automated benchmark accuracy.

The manual results are limited to the evaluated questions and do not establish general AI accuracy.

Further documentation:

- [Genie Analytical Instructions](docs/genie_instructions.md)
- [Genie SQL Examples](sql/07_genie_example_queries.sql)
- [Genie Validation Report](docs/genie_validation_report.md)

## 11. Repository Structure

```text
student-mental-health-databricks/
├── dashboards/
│   └── student_mental_health_dashboard.lvdash.json
├── data/
│   └── README.md
├── docs/
│   ├── architecture.md
│   ├── dashboard_report.md
│   ├── data_quality_report.md
│   ├── genie_instructions.md
│   ├── genie_validation_report.md
│   ├── gold_validation_report.md
│   └── silver_transformation_report.md
├── sql/
│   ├── 01_setup_schema.sql
│   ├── 02_bronze_ingestion.sql
│   ├── 03_data_quality_checks.sql
│   ├── 04_silver_transformations.sql
│   ├── 05_gold_analytical_views.sql
│   ├── 06_gold_validation.sql
│   └── 07_genie_example_queries.sql
├── .gitignore
└── README.md
```

## 12. Reproducing the Project

### Requirements

- Access to a compatible Databricks environment
- SQL warehouse
- Unity Catalog permissions
- Compatible source dataset
- Access to Databricks AI/BI and Genie for the corresponding components

### Execution

1. Obtain the source dataset as described in the dataset documentation.
2. Execute `01_setup_schema.sql`.
3. Upload the compatible CSV to the managed volume.
4. Execute `02_bronze_ingestion.sql`.
5. Run `03_data_quality_checks.sql`.
6. Execute `04_silver_transformations.sql`.
7. Execute `05_gold_analytical_views.sql`.
8. Run `06_gold_validation.sql`.
9. Import the dashboard JSON and configure the required SQL warehouse.
10. Configure Genie using the documented analytical instructions and curated SQL examples.

The project uses the `workspace.student_mental_health` namespace. Catalog, schema, volume, and warehouse settings may require adaptation in other Databricks environments.

The SQL scripts are intended for sequential execution rather than automated orchestration.

## 13. Responsible Analytics and Limitations

- The analysis is descriptive and cross-sectional.
- Statistical significance and causal effects have not been evaluated.
- Unequal sample sizes and potential confounding should be considered.
- Certain questionnaire definitions and measurement units require further verification.
- Help-seeking responses should not be interpreted as evidence that support was actually received.
- Genie validation covers a limited set of project-specific questions.
- Raw and transformed individual-level datasets are excluded from the repository.
- The dashboard definition contains queries and visualization configuration, not the underlying survey records.
- Live dashboard and Genie access depend on Databricks permissions.

## 14. Future Development

Potential extensions include:

- Inferential statistical modelling
- Multivariate regression analysis
- Python-based exploratory analytics
- Automated data quality testing
- Databricks workflow orchestration
- Expanded AI evaluation with independent benchmark questions
- Predictive modelling with appropriate ethical and methodological safeguards

These extensions are proposed future work and are not part of the current implementation.

## 15. Author

**Dato Abashidze, PhD**

Researcher and data analytics professional with a background in experimental research, quantitative data analysis, statistical modelling, and reproducible analytical workflows.

This project extends my research and statistical experience into cloud-based data engineering, business intelligence, and AI-assisted analytics.

**GitHub:** https://github.com/abadato

**Research publications:** https://www.researchgate.net/profile/Dato-Abashidze/research

## 16. Research Attribution

Nguyen, M.-H., Ho, M.-T., Nguyen, Q.-Y. T., & Vuong, Q.-H. (2019). A Dataset of Students’ Mental Health and Help-Seeking Behaviors in a Multicultural Environment. *Data, 4*(3), 124.

https://doi.org/10.3390/data4030124

Intermediate dataset source:

https://www.datascienceportfol.io/data-science-projects/sql

The contribution of this portfolio project is the independent technical implementation, analytical architecture, validation, dashboard development, and AI-assisted analytics rather than the original collection of survey data.