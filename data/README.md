# Dataset Documentation

## 1. Data Source

The working dataset was obtained through the Data Science Portfolio website:

https://www.datascienceportfol.io/data-science-projects/sql

**Working filename:** `datalab_export_student.csv`

The dataset appears to derive from a published research dataset investigating student mental health and help-seeking behaviors in a multicultural university environment in Japan.

## 2. Original Research Publication

Nguyen, M.-H., Ho, M.-T., Nguyen, Q.-Y. T., & Vuong, Q.-H. (2019). A Dataset of Students’ Mental Health and Help-Seeking Behaviors in a Multicultural Environment. *Data, 4*(3), 124.

**DOI:** https://doi.org/10.3390/data4030124

**Supplementary materials:** https://www.mdpi.com/2306-5729/4/3/124/s1

**Research institution:** Ritsumeikan Asia Pacific University, Japan.

**Data collection period:** October–December 2018.

The original publication reports 268 student survey responses and 51 variables. These characteristics are consistent with the eligible analytical population in this project. Record-level equivalence with the original supplementary dataset has not been independently verified.

## 3. Dataset License

The original research publication specifies a Creative Commons Attribution (CC BY) license for its dataset.

The licensing conditions of the intermediate CSV version obtained through Data Science Portfolio have not been independently verified.

The original CSV is therefore not redistributed in this repository.

## 4. Dataset Characteristics

| Characteristic | Value |
|---|---:|
| Raw imported records | 286 |
| Original variables | 51 |
| Eligible analytical records | 268 |
| Incomplete records | 18 |
| Analytical retention rate | 93.71% |
| International students | 201 |
| Domestic students | 67 |

The Databricks ingestion process adds a technical `_rescued_data` column, resulting in 52 Bronze-layer columns.

The 18 incomplete rows are retained in the Bronze and Silver layers but excluded from the primary analytical population.

## 5. Key Analytical Variables

| Original variable | Analytical variable | Description |
|---|---|---|
| `index` | `record_id` | Record identifier |
| `inter_dom` | `student_type` | International or domestic student |
| `age` | `age` | Age |
| `gender` | `gender` | Gender category |
| `academic` | `academic_level` | Academic level |
| `region` | `region` | Region of origin |
| `stay` | `length_of_stay` | Length of stay |
| `todep` | `depression_score` | Depression score |
| `tosc` | `social_connectedness_score` | Social connectedness score |
| `toas` | `acculturative_stress_score` | Acculturative stress score |
| `partner_bi` | `partner_support` | Binary partner help-seeking response |
| `friends_bi` | `friends_support` | Binary friends help-seeking response |
| `parents_bi` | `parents_support` | Binary parents help-seeking response |

## 6. Measurement Instruments

According to the original research publication, the survey incorporates elements of four established measurement instruments:

- Patient Health Questionnaire (PHQ-9)
- Acculturative Stress Scale for International Students (ASSIS)
- Social Connectedness Scale (SCS)
- General Health Help-Seeking Questionnaire (GHSQ)

The help-seeking variables should not be interpreted as confirmation that respondents actually received support.

For detailed questionnaire definitions and measurement procedures, consult the original research publication.

## 7. Data Privacy and Responsible Use

The dataset contains sensitive information relating to student mental health and demographic characteristics.

This repository does not distribute:

- Raw individual-level survey data.
- Transformed individual-level datasets.
- Database credentials or authentication tokens.
- Individual-level data exports.

The project is intended for educational, technical, and descriptive analytical purposes, not for clinical assessment or individual decision-making.

The original research authors retain credit for the data collection and research design.

## 8. Reproducing the Project

1. Obtain the dataset from the original publication or the documented intermediate source.
2. Verify that its structure matches the expected input schema.
3. Save the compatible working CSV as `datalab_export_student.csv`.
4. Create the required Databricks schema and managed volume.
5. Upload the CSV to the following volume path:

```
/Volumes/workspace/student_mental_health/raw_data/datalab_export_student.csv
```

6. Execute the SQL scripts in the documented sequence.
7. Validate record counts, data quality, and analytical outputs.

Using the original supplementary dataset rather than the intermediate CSV may produce different ingestion counts or require schema adjustments.

## 9. Project Scope

This project represents an independent technical implementation of a Databricks analytics workflow, including:

- Medallion Architecture
- Delta Lake tables
- SQL-based data transformations
- Data quality validation
- Aggregated analytical views
- AI/BI dashboard development
- Genie AI-assisted analytics
- Human-in-the-loop validation of AI-generated SQL

The contribution of this project is the analytical architecture, implementation, validation, and documentation rather than the original collection of survey data.