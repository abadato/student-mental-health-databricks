-- ============================================================
-- Project: International Student Mental Health Analytics
-- Platform: Databricks SQL
-- Script: 04_silver_transformations.sql
-- Layer: Silver
--
-- Purpose:
-- Transform raw Bronze data into a cleaned and structured
-- Delta table for downstream analytical processing.
--
-- Source:
-- workspace.student_mental_health.bronze_students_raw
--
-- Target:
-- workspace.student_mental_health.silver_students_cleaned
-- ============================================================

-- Preview numerical data transformations

SELECT
    `index` AS record_id,

    TRY_CAST(NULLIF(TRIM(age), '') AS INT)
        AS age,

    TRY_CAST(NULLIF(TRIM(stay), '') AS INT)
        AS length_of_stay,

    TRY_CAST(NULLIF(TRIM(todep), '') AS INT)
        AS depression_score,

    TRY_CAST(NULLIF(TRIM(tosc), '') AS INT)
        AS social_connectedness_score,

    TRY_CAST(NULLIF(TRIM(toas), '') AS INT)
        AS acculturative_stress_score

FROM workspace.student_mental_health.bronze_students_raw

LIMIT 10;

-- Preview categorical data transformations

SELECT
    `index` AS record_id,

    CASE TRIM(inter_dom)
        WHEN 'Inter' THEN 'International'
        WHEN 'Dom' THEN 'Domestic'
        ELSE NULLIF(TRIM(inter_dom), '')
    END AS student_type,

    NULLIF(TRIM(gender), '') AS gender,

    CASE TRIM(academic)
        WHEN 'Under' THEN 'Undergraduate'
        WHEN 'Grad' THEN 'Graduate'
        ELSE NULLIF(TRIM(academic), '')
    END AS academic_level,

    CASE TRIM(region)
        WHEN 'SEA' THEN 'Southeast Asia'
        WHEN 'EA' THEN 'East Asia'
        WHEN 'SA' THEN 'South Asia'
        WHEN 'JAP' THEN 'Japan'
        WHEN 'Others' THEN 'Others'
        ELSE NULLIF(TRIM(region), '')
    END AS region

FROM workspace.student_mental_health.bronze_students_raw

LIMIT 10;

-- Preview binary variable transformations

SELECT
    `index` AS record_id,

    CASE LOWER(TRIM(partner_bi))
        WHEN 'yes' THEN 1
        WHEN 'no' THEN 0
        ELSE NULL
    END AS partner_support,

    CASE LOWER(TRIM(friends_bi))
        WHEN 'yes' THEN 1
        WHEN 'no' THEN 0
        ELSE NULL
    END AS friends_support,

    CASE LOWER(TRIM(parents_bi))
        WHEN 'yes' THEN 1
        WHEN 'no' THEN 0
        ELSE NULL
    END AS parents_support

FROM workspace.student_mental_health.bronze_students_raw

LIMIT 10;

-- Preview data quality and analytical eligibility flags

WITH quality_checks AS (

    SELECT
        `index` AS record_id,

        -- Count missing primary analytical variables

        CASE WHEN NULLIF(TRIM(inter_dom), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(age), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(gender), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(stay), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(todep), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(tosc), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(toas), '') IS NULL
            THEN 1 ELSE 0 END

        AS missing_key_variables,

        -- Count invalid binary values

        CASE WHEN NULLIF(TRIM(partner_bi), '') IS NOT NULL
            AND LOWER(TRIM(partner_bi)) NOT IN ('yes', 'no')
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(friends_bi), '') IS NOT NULL
            AND LOWER(TRIM(friends_bi)) NOT IN ('yes', 'no')
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(parents_bi), '') IS NOT NULL
            AND LOWER(TRIM(parents_bi)) NOT IN ('yes', 'no')
            THEN 1 ELSE 0 END

        AS invalid_binary_values

    FROM workspace.student_mental_health.bronze_students_raw
)

SELECT
    record_id,
    missing_key_variables,
    invalid_binary_values,

    CASE
        WHEN missing_key_variables = 0 THEN 'Complete'
        ELSE 'Incomplete'
    END AS record_status,

    missing_key_variables = 0 AS is_analysis_eligible

FROM quality_checks

ORDER BY missing_key_variables DESC,
         TRY_CAST(record_id AS INT)

LIMIT 25;

-- ============================================================
-- Create the Silver Delta table
-- ============================================================

CREATE OR REPLACE TABLE
    workspace.student_mental_health.silver_students_cleaned

USING DELTA

AS

WITH transformed_data AS (

    SELECT

        -- Record identifier

        `index` AS record_id,

        -- Numerical transformations

        TRY_CAST(NULLIF(TRIM(age), '') AS INT)
            AS age,

        TRY_CAST(NULLIF(TRIM(stay), '') AS INT)
            AS length_of_stay,

        TRY_CAST(NULLIF(TRIM(todep), '') AS INT)
            AS depression_score,

        TRY_CAST(NULLIF(TRIM(tosc), '') AS INT)
            AS social_connectedness_score,

        TRY_CAST(NULLIF(TRIM(toas), '') AS INT)
            AS acculturative_stress_score,

        -- Categorical transformations

        CASE TRIM(inter_dom)
            WHEN 'Inter' THEN 'International'
            WHEN 'Dom' THEN 'Domestic'
            ELSE NULLIF(TRIM(inter_dom), '')
        END AS student_type,

        NULLIF(TRIM(gender), '') AS gender,

        CASE TRIM(academic)
            WHEN 'Under' THEN 'Undergraduate'
            WHEN 'Grad' THEN 'Graduate'
            ELSE NULLIF(TRIM(academic), '')
        END AS academic_level,

        CASE TRIM(region)
            WHEN 'SEA' THEN 'Southeast Asia'
            WHEN 'EA' THEN 'East Asia'
            WHEN 'SA' THEN 'South Asia'
            WHEN 'JAP' THEN 'Japan'
            WHEN 'Others' THEN 'Others'
            ELSE NULLIF(TRIM(region), '')
        END AS region,

        -- Binary transformations

        CASE LOWER(TRIM(partner_bi))
            WHEN 'yes' THEN 1
            WHEN 'no' THEN 0
            ELSE NULL
        END AS partner_support,

        CASE LOWER(TRIM(friends_bi))
            WHEN 'yes' THEN 1
            WHEN 'no' THEN 0
            ELSE NULL
        END AS friends_support,

        CASE LOWER(TRIM(parents_bi))
            WHEN 'yes' THEN 1
            WHEN 'no' THEN 0
            ELSE NULL
        END AS parents_support,

        -- Count missing primary analytical variables

        CASE WHEN NULLIF(TRIM(inter_dom), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(age), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(gender), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(stay), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(todep), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(tosc), '') IS NULL
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(toas), '') IS NULL
            THEN 1 ELSE 0 END

        AS missing_key_variables,

        -- Count invalid binary values

        CASE WHEN NULLIF(TRIM(partner_bi), '') IS NOT NULL
            AND LOWER(TRIM(partner_bi)) NOT IN ('yes', 'no')
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(friends_bi), '') IS NOT NULL
            AND LOWER(TRIM(friends_bi)) NOT IN ('yes', 'no')
            THEN 1 ELSE 0 END

        + CASE WHEN NULLIF(TRIM(parents_bi), '') IS NOT NULL
            AND LOWER(TRIM(parents_bi)) NOT IN ('yes', 'no')
            THEN 1 ELSE 0 END

        AS invalid_binary_values

    FROM workspace.student_mental_health.bronze_students_raw
)

-- Final record classification

SELECT
    *,

    CASE
        WHEN missing_key_variables = 0 THEN 'Complete'
        ELSE 'Incomplete'
    END AS record_status,

    missing_key_variables = 0 AS is_analysis_eligible

FROM transformed_data;

-- Validate Silver table record counts and quality flags

SELECT
    record_status,
    is_analysis_eligible,
    COUNT(*) AS number_of_records,
    SUM(invalid_binary_values) AS total_invalid_binary_values

FROM workspace.student_mental_health.silver_students_cleaned

GROUP BY
    record_status,
    is_analysis_eligible

ORDER BY record_status;

-- Validate record retention and identifier uniqueness

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT record_id) AS unique_records,

    COUNT_IF(
        record_id IS NULL OR TRIM(record_id) = ''
    ) AS missing_record_ids,

    COUNT_IF(is_analysis_eligible = TRUE)
        AS eligible_records,

    COUNT_IF(is_analysis_eligible = FALSE)
        AS excluded_records

FROM workspace.student_mental_health.silver_students_cleaned;

-- Verify Silver table structure and data types

SELECT
    ordinal_position,
    column_name,
    data_type

FROM workspace.information_schema.columns

WHERE table_schema = 'student_mental_health'
    AND table_name = 'silver_students_cleaned'

ORDER BY ordinal_position;

-- Check completeness of eligible Silver records

SELECT
    COUNT(*) AS eligible_records,

    COUNT_IF(student_type IS NULL)
        AS missing_student_type,

    COUNT_IF(age IS NULL)
        AS missing_age,

    COUNT_IF(gender IS NULL)
        AS missing_gender,

    COUNT_IF(length_of_stay IS NULL)
        AS missing_stay,

    COUNT_IF(depression_score IS NULL)
        AS missing_depression,

    COUNT_IF(social_connectedness_score IS NULL)
        AS missing_social_connectedness,

    COUNT_IF(acculturative_stress_score IS NULL)
        AS missing_acculturative_stress

FROM workspace.student_mental_health.silver_students_cleaned

WHERE is_analysis_eligible = TRUE;

-- Compare numerical distributions between Bronze and Silver

WITH bronze_stats AS (

    SELECT
        'Bronze' AS data_layer,

        COUNT(*) AS number_of_records,

        MIN(TRY_CAST(age AS INT)) AS min_age,
        MAX(TRY_CAST(age AS INT)) AS max_age,
        ROUND(AVG(TRY_CAST(age AS INT)), 2) AS avg_age,

        MIN(TRY_CAST(stay AS INT)) AS min_stay,
        MAX(TRY_CAST(stay AS INT)) AS max_stay,
        ROUND(AVG(TRY_CAST(stay AS INT)), 2) AS avg_stay,

        MIN(TRY_CAST(todep AS INT)) AS min_depression,
        MAX(TRY_CAST(todep AS INT)) AS max_depression,
        ROUND(AVG(TRY_CAST(todep AS INT)), 2) AS avg_depression,

        MIN(TRY_CAST(tosc AS INT)) AS min_social_connectedness,
        MAX(TRY_CAST(tosc AS INT)) AS max_social_connectedness,
        ROUND(AVG(TRY_CAST(tosc AS INT)), 2) AS avg_social_connectedness,

        MIN(TRY_CAST(toas AS INT)) AS min_acculturative_stress,
        MAX(TRY_CAST(toas AS INT)) AS max_acculturative_stress,
        ROUND(AVG(TRY_CAST(toas AS INT)), 2) AS avg_acculturative_stress

    FROM workspace.student_mental_health.bronze_students_raw

    WHERE NULLIF(TRIM(inter_dom), '') IS NOT NULL
),

silver_stats AS (

    SELECT
        'Silver' AS data_layer,

        COUNT(*) AS number_of_records,

        MIN(age) AS min_age,
        MAX(age) AS max_age,
        ROUND(AVG(age), 2) AS avg_age,

        MIN(length_of_stay) AS min_stay,
        MAX(length_of_stay) AS max_stay,
        ROUND(AVG(length_of_stay), 2) AS avg_stay,

        MIN(depression_score) AS min_depression,
        MAX(depression_score) AS max_depression,
        ROUND(AVG(depression_score), 2) AS avg_depression,

        MIN(social_connectedness_score) AS min_social_connectedness,
        MAX(social_connectedness_score) AS max_social_connectedness,
        ROUND(AVG(social_connectedness_score), 2) AS avg_social_connectedness,

        MIN(acculturative_stress_score) AS min_acculturative_stress,
        MAX(acculturative_stress_score) AS max_acculturative_stress,
        ROUND(AVG(acculturative_stress_score), 2) AS avg_acculturative_stress

    FROM workspace.student_mental_health.silver_students_cleaned

    WHERE is_analysis_eligible = TRUE
)

SELECT * FROM bronze_stats

UNION ALL

SELECT * FROM silver_stats

ORDER BY data_layer;

-- Validate categorical distributions in the Silver layer

WITH categorical_values AS (

    SELECT
        'student_type' AS variable,
        student_type AS category
    FROM workspace.student_mental_health.silver_students_cleaned
    WHERE is_analysis_eligible = TRUE

    UNION ALL

    SELECT
        'gender',
        gender
    FROM workspace.student_mental_health.silver_students_cleaned
    WHERE is_analysis_eligible = TRUE

    UNION ALL

    SELECT
        'academic_level',
        academic_level
    FROM workspace.student_mental_health.silver_students_cleaned
    WHERE is_analysis_eligible = TRUE

    UNION ALL

    SELECT
        'region',
        region
    FROM workspace.student_mental_health.silver_students_cleaned
    WHERE is_analysis_eligible = TRUE
)

SELECT
    variable,
    category,
    COUNT(*) AS number_of_records,
    ROUND(COUNT(*) * 100.0 / 268, 2) AS percentage

FROM categorical_values

GROUP BY variable, category

ORDER BY variable, number_of_records DESC;

-- Validate binary variable distributions in the Silver layer

WITH binary_values AS (

    SELECT
        'partner_support' AS variable,
        partner_support AS response
    FROM workspace.student_mental_health.silver_students_cleaned
    WHERE is_analysis_eligible = TRUE

    UNION ALL

    SELECT
        'friends_support',
        friends_support
    FROM workspace.student_mental_health.silver_students_cleaned
    WHERE is_analysis_eligible = TRUE

    UNION ALL

    SELECT
        'parents_support',
        parents_support
    FROM workspace.student_mental_health.silver_students_cleaned
    WHERE is_analysis_eligible = TRUE
)

SELECT
    variable,

    COUNT(*) AS total_records,

    COUNT_IF(response = 1) AS yes_count,

    COUNT_IF(response = 0) AS no_count,

    COUNT_IF(response IS NULL) AS missing_count,

    COUNT_IF(response NOT IN (0, 1)) AS invalid_count,

    ROUND(AVG(response) * 100, 2) AS yes_percentage

FROM binary_values

GROUP BY variable

ORDER BY variable;