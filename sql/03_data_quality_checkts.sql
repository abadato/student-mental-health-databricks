-- ============================================================
-- Project: International Student Mental Health Analytics
-- Platform: Databricks SQL
-- Script: 03_data_quality_checks.sql
-- Layer: Bronze
--
-- Purpose:
-- Assess data completeness, uniqueness, numerical validity,
-- categorical consistency and binary variable encoding
-- before transforming data into the Silver layer.
--
-- Source table:
-- workspace.student_mental_health.bronze_students_raw
-- ============================================================

-- Check total number of records

SELECT COUNT(*) AS total_records
FROM workspace.student_mental_health.bronze_students_raw;

-- Check total number of columns

SELECT COUNT(*) AS total_columns
FROM workspace.information_schema.columns
WHERE table_schema = 'student_mental_health'
  AND table_name = 'bronze_students_raw';



-- Check for rescued data during CSV ingestion

SELECT
    COUNT(*) AS total_records,
    COUNT(_rescued_data) AS rescued_records
FROM workspace.student_mental_health.bronze_students_raw;

-- Identify exact duplicate records

WITH total AS (
    SELECT COUNT(*) AS total_records
    FROM workspace.student_mental_health.bronze_students_raw
),
unique_rows AS (
    SELECT COUNT(*) AS unique_records
    FROM (
        SELECT DISTINCT *
        FROM workspace.student_mental_health.bronze_students_raw
    ) AS distinct_data
)

SELECT
    total_records,
    unique_records,
    total_records - unique_records AS duplicate_records
FROM total
CROSS JOIN unique_rows;

-- Check completeness and uniqueness of the index

SELECT
    COUNT(*) AS total_records,
    COUNT(`index`) AS non_null_indices,
    COUNT(DISTINCT `index`) AS unique_indices,
    COUNT_IF(
        `index` IS NULL OR TRIM(`index`) = ''
    ) AS missing_indices
FROM workspace.student_mental_health.bronze_students_raw;

-- Check missing values in key analytical variables

SELECT
    COUNT(*) AS total_records,

    COUNT_IF(inter_dom IS NULL OR TRIM(inter_dom) = '')
        AS missing_student_type,

    COUNT_IF(age IS NULL OR TRIM(age) = '')
        AS missing_age,

    COUNT_IF(gender IS NULL OR TRIM(gender) = '')
        AS missing_gender,

    COUNT_IF(stay IS NULL OR TRIM(stay) = '')
        AS missing_stay,

    COUNT_IF(todep IS NULL OR TRIM(todep) = '')
        AS missing_depression,

    COUNT_IF(tosc IS NULL OR TRIM(tosc) = '')
        AS missing_social_connectedness,

    COUNT_IF(toas IS NULL OR TRIM(toas) = '')
        AS missing_acculturative_stress

FROM workspace.student_mental_health.bronze_students_raw;

-- Identify missing-value patterns across key variables

WITH missing_pattern AS (
    SELECT
        `index`,

        CASE WHEN inter_dom IS NULL
            OR TRIM(inter_dom) = ''
            THEN 1 ELSE 0 END

        + CASE WHEN age IS NULL
            OR TRIM(age) = ''
            THEN 1 ELSE 0 END

        + CASE WHEN gender IS NULL
            OR TRIM(gender) = ''
            THEN 1 ELSE 0 END

        + CASE WHEN stay IS NULL
            OR TRIM(stay) = ''
            THEN 1 ELSE 0 END

        + CASE WHEN todep IS NULL
            OR TRIM(todep) = ''
            THEN 1 ELSE 0 END

        + CASE WHEN tosc IS NULL
            OR TRIM(tosc) = ''
            THEN 1 ELSE 0 END

        + CASE WHEN toas IS NULL
            OR TRIM(toas) = ''
            THEN 1 ELSE 0 END

        AS missing_variables

    FROM workspace.student_mental_health.bronze_students_raw
)

SELECT
    missing_variables,
    COUNT(*) AS number_of_records
FROM missing_pattern
GROUP BY missing_variables
ORDER BY missing_variables;

-- Inspect records with missing student type

SELECT *
FROM workspace.student_mental_health.bronze_students_raw
WHERE inter_dom IS NULL
    OR TRIM(inter_dom) = ''
ORDER BY TRY_CAST(`index` AS INT);

-- Inspect numerical ranges of key analytical variables

SELECT
    MIN(TRY_CAST(age AS INT)) AS min_age,
    MAX(TRY_CAST(age AS INT)) AS max_age,

    MIN(TRY_CAST(stay AS INT)) AS min_stay,
    MAX(TRY_CAST(stay AS INT)) AS max_stay,

    MIN(TRY_CAST(todep AS INT)) AS min_depression,
    MAX(TRY_CAST(todep AS INT)) AS max_depression,

    MIN(TRY_CAST(tosc AS INT)) AS min_social_connectedness,
    MAX(TRY_CAST(tosc AS INT)) AS max_social_connectedness,

    MIN(TRY_CAST(toas AS INT)) AS min_acculturative_stress,
    MAX(TRY_CAST(toas AS INT)) AS max_acculturative_stress

FROM workspace.student_mental_health.bronze_students_raw;

-- Check for failed numerical conversions

SELECT
    COUNT(*) AS total_records,

    COUNT_IF(
        age IS NOT NULL
        AND TRIM(age) <> ''
        AND TRY_CAST(age AS INT) IS NULL
    ) AS invalid_age,

    COUNT_IF(
        stay IS NOT NULL
        AND TRIM(stay) <> ''
        AND TRY_CAST(stay AS INT) IS NULL
    ) AS invalid_stay,

    COUNT_IF(
        todep IS NOT NULL
        AND TRIM(todep) <> ''
        AND TRY_CAST(todep AS INT) IS NULL
    ) AS invalid_depression,

    COUNT_IF(
        tosc IS NOT NULL
        AND TRIM(tosc) <> ''
        AND TRY_CAST(tosc AS INT) IS NULL
    ) AS invalid_social_connectedness,

    COUNT_IF(
        toas IS NOT NULL
        AND TRIM(toas) <> ''
        AND TRY_CAST(toas AS INT) IS NULL
    ) AS invalid_acculturative_stress

FROM workspace.student_mental_health.bronze_students_raw;

-- Validate student type categories

SELECT
    inter_dom,
    COUNT(*) AS number_of_records
FROM workspace.student_mental_health.bronze_students_raw
GROUP BY inter_dom
ORDER BY number_of_records DESC;

-- Validate gender categories

SELECT
    gender,
    COUNT(*) AS number_of_records
FROM workspace.student_mental_health.bronze_students_raw
GROUP BY gender
ORDER BY number_of_records DESC;

-- Validate academic level categories

SELECT
    academic,
    COUNT(*) AS number_of_records
FROM workspace.student_mental_health.bronze_students_raw
GROUP BY academic
ORDER BY number_of_records DESC;

-- Validate region categories

SELECT
    region,
    COUNT(*) AS number_of_records
FROM workspace.student_mental_health.bronze_students_raw
GROUP BY region
ORDER BY number_of_records DESC;

-- Initial exploratory binary validation
-- Provisional assumption: binary values are encoded as 0 and 1.
-- Subsequent investigation revealed Yes/No encoding.
-- Retained to document the data quality investigation.

SELECT
    CASE
        WHEN inter_dom IS NULL OR TRIM(inter_dom) = ''
        THEN 'Incomplete'
        ELSE 'Primary analysis eligible'
    END AS record_status,

    COUNT(*) AS total_records,

    COUNT_IF(
        partner_bi IS NOT NULL
        AND TRIM(partner_bi) <> ''
        AND TRIM(partner_bi) NOT IN ('0', '1')
    ) AS invalid_partner_bi,

    COUNT_IF(
        friends_bi IS NOT NULL
        AND TRIM(friends_bi) <> ''
        AND TRIM(friends_bi) NOT IN ('0', '1')
    ) AS invalid_friends_bi,

    COUNT_IF(
        parents_bi IS NOT NULL
        AND TRIM(parents_bi) <> ''
        AND TRIM(parents_bi) NOT IN ('0', '1')
    ) AS invalid_parents_bi

FROM workspace.student_mental_health.bronze_students_raw

GROUP BY 1
ORDER BY 1;

-- Investigate actual binary variable encoding

SELECT
    'partner_bi' AS variable,
    partner_bi AS observed_value,
    COUNT(*) AS number_of_records
FROM workspace.student_mental_health.bronze_students_raw
WHERE inter_dom IS NOT NULL
    AND TRIM(inter_dom) <> ''
GROUP BY partner_bi

UNION ALL

SELECT
    'friends_bi' AS variable,
    friends_bi AS observed_value,
    COUNT(*) AS number_of_records
FROM workspace.student_mental_health.bronze_students_raw
WHERE inter_dom IS NOT NULL
    AND TRIM(inter_dom) <> ''
GROUP BY friends_bi

UNION ALL

SELECT
    'parents_bi' AS variable,
    parents_bi AS observed_value,
    COUNT(*) AS number_of_records
FROM workspace.student_mental_health.bronze_students_raw
WHERE inter_dom IS NOT NULL
    AND TRIM(inter_dom) <> ''
GROUP BY parents_bi

ORDER BY variable, number_of_records DESC;

-- Validate binary variables using the observed encoding

SELECT
    CASE
        WHEN inter_dom IS NULL OR TRIM(inter_dom) = ''
        THEN 'Incomplete'
        ELSE 'Primary analysis eligible'
    END AS record_status,

    COUNT(*) AS total_records,

    COUNT_IF(
        partner_bi IS NOT NULL
        AND TRIM(partner_bi) <> ''
        AND LOWER(TRIM(partner_bi)) NOT IN ('yes', 'no')
    ) AS invalid_partner_bi,

    COUNT_IF(
        friends_bi IS NOT NULL
        AND TRIM(friends_bi) <> ''
        AND LOWER(TRIM(friends_bi)) NOT IN ('yes', 'no')
    ) AS invalid_friends_bi,

    COUNT_IF(
        parents_bi IS NOT NULL
        AND TRIM(parents_bi) <> ''
        AND LOWER(TRIM(parents_bi)) NOT IN ('yes', 'no')
    ) AS invalid_parents_bi

FROM workspace.student_mental_health.bronze_students_raw

GROUP BY 1
ORDER BY 1;