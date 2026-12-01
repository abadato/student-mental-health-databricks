-- ============================================================
-- Project: International Student Mental Health Analytics
-- Platform: Databricks SQL
-- Script: 05_gold_analytical_views.sql
-- Layer: Gold
--
-- Purpose:
-- Develop analytical views, descriptive statistics,
-- mental health KPIs and dashboard-ready aggregations.
--
-- Source:
-- workspace.student_mental_health.silver_students_cleaned
-- ============================================================

-- Create the Gold analytical base view

CREATE OR REPLACE VIEW
    workspace.student_mental_health.gold_students_eligible
AS
SELECT
    record_id,
    age,
    length_of_stay,
    depression_score,
    social_connectedness_score,
    acculturative_stress_score,
    student_type,
    gender,
    academic_level,
    region,
    partner_support,
    friends_support,
    parents_support

FROM workspace.student_mental_health.silver_students_cleaned

WHERE is_analysis_eligible = TRUE;

-- Validate the Gold analytical base view

SELECT
    COUNT(*) AS total_records,

    COUNT(DISTINCT record_id) AS unique_records,

    COUNT_IF(student_type = 'International')
        AS international_students,

    COUNT_IF(student_type = 'Domestic')
        AS domestic_students,

    COUNT_IF(depression_score IS NULL)
        AS missing_depression_scores

FROM workspace.student_mental_health.gold_students_eligible;

-- ============================================================
-- Overall mental health KPIs
-- ============================================================

CREATE OR REPLACE VIEW
    workspace.student_mental_health.gold_overall_kpis
AS
SELECT
    COUNT(*) AS total_students,

    COUNT_IF(student_type = 'International')
        AS international_students,

    COUNT_IF(student_type = 'Domestic')
        AS domestic_students,

    ROUND(
        COUNT_IF(student_type = 'International')
        * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS international_percentage,

    ROUND(AVG(age), 2)
        AS avg_age,

    ROUND(AVG(length_of_stay), 2)
        AS avg_length_of_stay,

    ROUND(AVG(depression_score), 2)
        AS avg_depression_score,

    ROUND(AVG(social_connectedness_score), 2)
        AS avg_social_connectedness,

    ROUND(AVG(acculturative_stress_score), 2)
        AS avg_acculturative_stress

FROM workspace.student_mental_health.gold_students_eligible;

-- Validate the overall KPI view

SELECT *
FROM workspace.student_mental_health.gold_overall_kpis;

-- ============================================================
-- International vs. domestic student comparison
-- ============================================================

CREATE OR REPLACE VIEW
    workspace.student_mental_health.gold_student_type_comparison
AS
SELECT
    student_type,

    COUNT(*) AS total_students,

    ROUND(
        COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER (),
        2
    ) AS sample_percentage,

    ROUND(AVG(age), 2)
        AS avg_age,

    ROUND(AVG(length_of_stay), 2)
        AS avg_length_of_stay,

    ROUND(AVG(depression_score), 2)
        AS avg_depression_score,

    ROUND(STDDEV_SAMP(depression_score), 2)
        AS sd_depression_score,

    MEDIAN(depression_score)
        AS median_depression_score,

    ROUND(AVG(social_connectedness_score), 2)
        AS avg_social_connectedness,

    ROUND(STDDEV_SAMP(social_connectedness_score), 2)
        AS sd_social_connectedness,

    ROUND(AVG(acculturative_stress_score), 2)
        AS avg_acculturative_stress,

    ROUND(STDDEV_SAMP(acculturative_stress_score), 2)
        AS sd_acculturative_stress

FROM workspace.student_mental_health.gold_students_eligible

GROUP BY student_type;

-- Validate the student comparison view

SELECT *
FROM workspace.student_mental_health.gold_student_type_comparison

ORDER BY total_students DESC;

-- ============================================================
-- Length of stay analysis
-- Explore the distribution among international students
-- ============================================================

SELECT
    length_of_stay,

    COUNT(*) AS total_students,

    ROUND(
        COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER (),
        2
    ) AS sample_percentage

FROM workspace.student_mental_health.gold_students_eligible

WHERE student_type = 'International'

GROUP BY length_of_stay

ORDER BY length_of_stay;

-- ============================================================
-- Length of stay analysis among international students
--
-- Sparse upper categories are combined to improve
-- the stability of descriptive group comparisons.
-- ============================================================

CREATE OR REPLACE VIEW
    workspace.student_mental_health.gold_length_of_stay_analysis
AS

WITH grouped_students AS (

    SELECT
        *,

        CASE
            WHEN length_of_stay = 1 THEN '1'
            WHEN length_of_stay = 2 THEN '2'
            WHEN length_of_stay = 3 THEN '3'
            WHEN length_of_stay >= 4 THEN '4+'
            ELSE 'Other'
        END AS stay_group,

        CASE
            WHEN length_of_stay = 1 THEN 1
            WHEN length_of_stay = 2 THEN 2
            WHEN length_of_stay = 3 THEN 3
            WHEN length_of_stay >= 4 THEN 4
            ELSE 5
        END AS stay_group_order

    FROM workspace.student_mental_health.gold_students_eligible

    WHERE student_type = 'International'
)

SELECT
    stay_group,

    stay_group_order,

    COUNT(*) AS total_students,

    ROUND(
        COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER (),
        2
    ) AS sample_percentage,

    ROUND(AVG(depression_score), 2)
        AS avg_depression_score,

    ROUND(STDDEV_SAMP(depression_score), 2)
        AS sd_depression_score,

    MEDIAN(depression_score)
        AS median_depression_score,

    ROUND(AVG(social_connectedness_score), 2)
        AS avg_social_connectedness,

    ROUND(STDDEV_SAMP(social_connectedness_score), 2)
        AS sd_social_connectedness,

    ROUND(AVG(acculturative_stress_score), 2)
        AS avg_acculturative_stress,

    ROUND(STDDEV_SAMP(acculturative_stress_score), 2)
        AS sd_acculturative_stress

FROM grouped_students

GROUP BY
    stay_group,
    stay_group_order;

    -- Validate the length of stay analytical view

SELECT *
FROM workspace.student_mental_health.gold_length_of_stay_analysis

ORDER BY stay_group_order;

-- ============================================================
-- Correlation analysis
-- Pearson correlations for the overall sample
-- and separately by student type
-- ============================================================

CREATE OR REPLACE VIEW
    workspace.student_mental_health.gold_correlation_analysis
AS

WITH analysis_groups AS (

    SELECT
        'All students' AS analysis_group,
        depression_score,
        social_connectedness_score,
        acculturative_stress_score,
        length_of_stay

    FROM workspace.student_mental_health.gold_students_eligible

    UNION ALL

    SELECT
        student_type AS analysis_group,
        depression_score,
        social_connectedness_score,
        acculturative_stress_score,
        length_of_stay

    FROM workspace.student_mental_health.gold_students_eligible
)

SELECT
    analysis_group,

    COUNT(*) AS total_students,

    ROUND(
        CORR(depression_score, social_connectedness_score),
        4
    ) AS corr_depression_social,

    ROUND(
        CORR(depression_score, acculturative_stress_score),
        4
    ) AS corr_depression_stress,

    ROUND(
        CORR(social_connectedness_score, acculturative_stress_score),
        4
    ) AS corr_social_stress,

    ROUND(
        CORR(length_of_stay, depression_score),
        4
    ) AS corr_stay_depression,

    ROUND(
        CORR(length_of_stay, social_connectedness_score),
        4
    ) AS corr_stay_social,

    ROUND(
        CORR(length_of_stay, acculturative_stress_score),
        4
    ) AS corr_stay_stress

FROM analysis_groups

GROUP BY analysis_group;

-- Validate the correlation analysis view

SELECT *
FROM workspace.student_mental_health.gold_correlation_analysis

ORDER BY total_students DESC;

-- ============================================================
-- Support-seeking analysis
-- Preview wide-to-long transformation
-- ============================================================

SELECT
    record_id,
    student_type,
    depression_score,
    social_connectedness_score,
    acculturative_stress_score,
    support_source,
    support_response

FROM workspace.student_mental_health.gold_students_eligible

UNPIVOT INCLUDE NULLS (
    support_response
    FOR support_source IN (
        partner_support AS Partner,
        friends_support AS Friends,
        parents_support AS Parents
    )
)

ORDER BY record_id, support_source

LIMIT 15;

-- Validate the wide-to-long transformation

WITH support_long AS (

    SELECT
        record_id,
        support_source,
        support_response

    FROM workspace.student_mental_health.gold_students_eligible

    UNPIVOT INCLUDE NULLS (
        support_response
        FOR support_source IN (
            partner_support AS Partner,
            friends_support AS Friends,
            parents_support AS Parents
        )
    )
)

SELECT
    support_source,

    COUNT(*) AS total_responses,

    COUNT(DISTINCT record_id) AS unique_students,

    COUNT_IF(support_response = 1) AS yes_count,

    COUNT_IF(support_response = 0) AS no_count,

    COUNT_IF(support_response IS NULL) AS missing_count

FROM support_long

GROUP BY support_source

ORDER BY support_source;

-- ============================================================
-- Support-seeking analysis
-- Compare mental health indicators by support source
-- and binary response
-- ============================================================

CREATE OR REPLACE VIEW
    workspace.student_mental_health.gold_support_analysis
AS

WITH support_long AS (

    SELECT
        record_id,
        depression_score,
        social_connectedness_score,
        acculturative_stress_score,
        support_source,
        support_response

    FROM workspace.student_mental_health.gold_students_eligible

    UNPIVOT INCLUDE NULLS (
        support_response
        FOR support_source IN (
            partner_support AS Partner,
            friends_support AS Friends,
            parents_support AS Parents
        )
    )
)

SELECT
    support_source,

    CASE
        WHEN support_response = 1 THEN 'Yes'
        WHEN support_response = 0 THEN 'No'
        ELSE 'Missing or invalid'
    END AS response_label,

    COUNT(*) AS total_students,

    ROUND(
        COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER (
            PARTITION BY support_source
        ),
        2
    ) AS response_percentage,

    ROUND(AVG(depression_score), 2)
        AS avg_depression_score,

    ROUND(STDDEV_SAMP(depression_score), 2)
        AS sd_depression_score,

    MEDIAN(depression_score)
        AS median_depression_score,

    ROUND(AVG(social_connectedness_score), 2)
        AS avg_social_connectedness,

    ROUND(STDDEV_SAMP(social_connectedness_score), 2)
        AS sd_social_connectedness,

    ROUND(AVG(acculturative_stress_score), 2)
        AS avg_acculturative_stress,

    ROUND(STDDEV_SAMP(acculturative_stress_score), 2)
        AS sd_acculturative_stress

FROM support_long

GROUP BY
    support_source,
    support_response;

    -- Validate the support analysis view

SELECT *
FROM workspace.student_mental_health.gold_support_analysis

ORDER BY
    support_source,
    response_label DESC;

    -- ============================================================
-- Demographic profiles
-- Analyse student composition and mental health indicators
-- across demographic dimensions
-- ============================================================

CREATE OR REPLACE VIEW
    workspace.student_mental_health.gold_demographic_profiles
AS

WITH demographic_long AS (

    SELECT
        record_id,
        student_type,
        age,
        depression_score,
        social_connectedness_score,
        acculturative_stress_score,
        demographic_dimension,
        demographic_category

    FROM workspace.student_mental_health.gold_students_eligible

    UNPIVOT INCLUDE NULLS (
        demographic_category
        FOR demographic_dimension IN (
            gender AS Gender,
            academic_level AS Academic_level,
            region AS Region
        )
    )
)

SELECT
    demographic_dimension,

    demographic_category,

    COUNT(*) AS total_students,

    ROUND(
        COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER (
            PARTITION BY demographic_dimension
        ),
        2
    ) AS sample_percentage,

    COUNT_IF(student_type = 'International')
        AS international_students,

    COUNT_IF(student_type = 'Domestic')
        AS domestic_students,

    ROUND(AVG(age), 2)
        AS avg_age,

    ROUND(AVG(depression_score), 2)
        AS avg_depression_score,

    ROUND(STDDEV_SAMP(depression_score), 2)
        AS sd_depression_score,

    ROUND(AVG(social_connectedness_score), 2)
        AS avg_social_connectedness,

    ROUND(AVG(acculturative_stress_score), 2)
        AS avg_acculturative_stress

FROM demographic_long

GROUP BY
    demographic_dimension,
    demographic_category;

    -- Validate the demographic profile view

SELECT *
FROM workspace.student_mental_health.gold_demographic_profiles

ORDER BY
    demographic_dimension,
    total_students DESC;