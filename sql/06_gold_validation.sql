-- ============================================================
-- Project: International Student Mental Health Analytics
-- Platform: Databricks SQL
-- Script: 06_gold_validation.sql
-- Layer: Gold
-- Purpose: Validate analytical views, record counts,
-- aggregation consistency and analytical data integrity.
-- ============================================================

-- Check the existence of Gold analytical views

SELECT
    table_catalog,
    table_schema,
    table_name,
    table_type

FROM workspace.information_schema.tables

WHERE table_schema = 'student_mental_health'
    AND table_name LIKE 'gold_%'

ORDER BY table_name;

-- Validate expected row counts across Gold views

WITH view_counts AS (

    SELECT
        'gold_students_eligible' AS view_name,
        268 AS expected_rows,
        COUNT(*) AS actual_rows
    FROM workspace.student_mental_health.gold_students_eligible

    UNION ALL

    SELECT
        'gold_overall_kpis',
        1,
        COUNT(*)
    FROM workspace.student_mental_health.gold_overall_kpis

    UNION ALL

    SELECT
        'gold_student_type_comparison',
        2,
        COUNT(*)
    FROM workspace.student_mental_health.gold_student_type_comparison

    UNION ALL

    SELECT
        'gold_length_of_stay_analysis',
        4,
        COUNT(*)
    FROM workspace.student_mental_health.gold_length_of_stay_analysis

    UNION ALL

    SELECT
        'gold_correlation_analysis',
        3,
        COUNT(*)
    FROM workspace.student_mental_health.gold_correlation_analysis

    UNION ALL

    SELECT
        'gold_support_analysis',
        6,
        COUNT(*)
    FROM workspace.student_mental_health.gold_support_analysis

    UNION ALL

    SELECT
        'gold_demographic_profiles',
        9,
        COUNT(*)
    FROM workspace.student_mental_health.gold_demographic_profiles
)

SELECT
    view_name,
    expected_rows,
    actual_rows,

    actual_rows - expected_rows AS row_difference,

    CASE
        WHEN actual_rows = expected_rows THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM view_counts

ORDER BY view_name;

-- ============================================================
-- Bronze-Silver-Gold record reconciliation
-- Validate record preservation and analytical eligibility
-- ============================================================

WITH bronze_counts AS (

    SELECT
        COUNT(*) AS bronze_total,
        COUNT(DISTINCT `index`) AS bronze_unique_ids

    FROM workspace.student_mental_health.bronze_students_raw
),

silver_counts AS (

    SELECT
        COUNT(*) AS silver_total,
        COUNT(DISTINCT record_id) AS silver_unique_ids,

        COUNT_IF(is_analysis_eligible = TRUE)
            AS silver_eligible,

        COUNT_IF(is_analysis_eligible = FALSE)
            AS silver_ineligible

    FROM workspace.student_mental_health.silver_students_cleaned
),

gold_counts AS (

    SELECT
        COUNT(*) AS gold_total,
        COUNT(DISTINCT record_id) AS gold_unique_ids

    FROM workspace.student_mental_health.gold_students_eligible
)

SELECT
    bronze_total,
    bronze_unique_ids,
    silver_total,
    silver_unique_ids,
    silver_eligible,
    silver_ineligible,
    gold_total,
    gold_unique_ids,

    bronze_total - silver_total
        AS bronze_silver_difference,

    silver_eligible - gold_total
        AS silver_gold_difference,

    silver_total - (silver_eligible + silver_ineligible)
        AS eligibility_difference,

    ROUND(
        gold_total * 100.0 / NULLIF(bronze_total, 0),
        2
    ) AS retention_percentage,

    CASE
        WHEN bronze_total = silver_total
            AND silver_eligible = gold_total
            AND silver_total = silver_eligible + silver_ineligible
            AND bronze_total = bronze_unique_ids
            AND silver_total = silver_unique_ids
            AND gold_total = gold_unique_ids
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM bronze_counts

CROSS JOIN silver_counts

CROSS JOIN gold_counts;

-- ============================================================
-- Record-level integrity validation
-- Identify unmatched record IDs across analytical layers
-- ============================================================

WITH bronze_ids AS (

    SELECT TRIM(`index`) AS record_id
    FROM workspace.student_mental_health.bronze_students_raw
),

silver_ids AS (

    SELECT record_id
    FROM workspace.student_mental_health.silver_students_cleaned
),

silver_eligible_ids AS (

    SELECT record_id
    FROM workspace.student_mental_health.silver_students_cleaned
    WHERE is_analysis_eligible = TRUE
),

gold_ids AS (

    SELECT record_id
    FROM workspace.student_mental_health.gold_students_eligible
),

integrity_checks AS (

    -- Check 1: Bronze records missing from Silver

    SELECT
        'Bronze to Silver' AS validation_check,
        COUNT(*) AS unmatched_records

    FROM bronze_ids AS b

    LEFT ANTI JOIN silver_ids AS s
        ON b.record_id = s.record_id

    UNION ALL

    -- Check 2: Unexpected records in Silver

    SELECT
        'Silver to Bronze',
        COUNT(*)

    FROM silver_ids AS s

    LEFT ANTI JOIN bronze_ids AS b
        ON s.record_id = b.record_id

    UNION ALL

    -- Check 3: Eligible Silver records missing from Gold

    SELECT
        'Eligible Silver to Gold',
        COUNT(*)

    FROM silver_eligible_ids AS s

    LEFT ANTI JOIN gold_ids AS g
        ON s.record_id = g.record_id

    UNION ALL

    -- Check 4: Unexpected records in Gold

    SELECT
        'Gold to Eligible Silver',
        COUNT(*)

    FROM gold_ids AS g

    LEFT ANTI JOIN silver_eligible_ids AS s
        ON g.record_id = s.record_id
)

SELECT
    validation_check,
    unmatched_records,

    CASE
        WHEN unmatched_records = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM integrity_checks

ORDER BY validation_check;

-- ============================================================
-- Aggregation consistency validation
-- Validate student counts and percentage distributions
-- across Gold analytical views
-- ============================================================

WITH base_counts AS (

    SELECT
        COUNT(*) AS total_students,

        COUNT_IF(student_type = 'International')
            AS international_students

    FROM workspace.student_mental_health.gold_students_eligible
),

aggregation_checks AS (

    -- Check 1: Overall KPIs

    SELECT
        'Overall KPIs' AS validation_check,
        b.total_students AS expected_students,
        k.total_students AS actual_students,
        CAST(NULL AS DOUBLE) AS percentage_sum

    FROM workspace.student_mental_health.gold_overall_kpis AS k

    CROSS JOIN base_counts AS b

    UNION ALL

    -- Check 2: Student type comparison

    SELECT
        'Student type comparison',
        b.total_students,
        SUM(v.total_students),
        SUM(v.sample_percentage)

    FROM workspace.student_mental_health.gold_student_type_comparison AS v

    CROSS JOIN base_counts AS b

    GROUP BY b.total_students

    UNION ALL

    -- Check 3: Length of stay

    SELECT
        'Length of stay',
        b.international_students,
        SUM(v.total_students),
        SUM(v.sample_percentage)

    FROM workspace.student_mental_health.gold_length_of_stay_analysis AS v

    CROSS JOIN base_counts AS b

    GROUP BY b.international_students

    UNION ALL

    -- Checks 4-6: Support sources

    SELECT
        CONCAT('Support: ', v.support_source),
        b.total_students,
        SUM(v.total_students),
        SUM(v.response_percentage)

    FROM workspace.student_mental_health.gold_support_analysis AS v

    CROSS JOIN base_counts AS b

    GROUP BY
        v.support_source,
        b.total_students

    UNION ALL

    -- Checks 7-9: Demographic dimensions

    SELECT
        CONCAT('Demographic: ', v.demographic_dimension),
        b.total_students,
        SUM(v.total_students),
        SUM(v.sample_percentage)

    FROM workspace.student_mental_health.gold_demographic_profiles AS v

    CROSS JOIN base_counts AS b

    GROUP BY
        v.demographic_dimension,
        b.total_students
)

SELECT
    validation_check,
    expected_students,
    actual_students,

    actual_students - expected_students
        AS student_count_difference,

    ROUND(percentage_sum, 2)
        AS percentage_sum,

    CASE
        WHEN actual_students = expected_students
            THEN 'PASS'
        ELSE 'FAIL'
    END AS count_status,

    CASE
        WHEN percentage_sum IS NULL
            THEN 'N/A'
        WHEN ABS(percentage_sum - 100) <= 0.05
            THEN 'PASS'
        ELSE 'FAIL'
    END AS percentage_status

FROM aggregation_checks

ORDER BY validation_check;

-- ============================================================
-- Numerical consistency validation
-- Reconstruct weighted means from aggregated Gold views
-- and compare them with student-level reference values
-- ============================================================

WITH reference_means AS (

    SELECT
        'All students' AS analysis_population,

        AVG(depression_score) AS ref_depression,
        AVG(social_connectedness_score) AS ref_social,
        AVG(acculturative_stress_score) AS ref_stress

    FROM workspace.student_mental_health.gold_students_eligible

    UNION ALL

    SELECT
        'International',

        AVG(depression_score),
        AVG(social_connectedness_score),
        AVG(acculturative_stress_score)

    FROM workspace.student_mental_health.gold_students_eligible

    WHERE student_type = 'International'
),

aggregated_data AS (

    -- Overall KPIs

    SELECT
        'Overall KPIs' AS validation_check,
        'All students' AS analysis_population,
        total_students,
        avg_depression_score,
        avg_social_connectedness,
        avg_acculturative_stress

    FROM workspace.student_mental_health.gold_overall_kpis

    UNION ALL

    -- Student type comparison

    SELECT
        'Student type comparison',
        'All students',
        total_students,
        avg_depression_score,
        avg_social_connectedness,
        avg_acculturative_stress

    FROM workspace.student_mental_health.gold_student_type_comparison

    UNION ALL

    -- Length of stay

    SELECT
        'Length of stay',
        'International',
        total_students,
        avg_depression_score,
        avg_social_connectedness,
        avg_acculturative_stress

    FROM workspace.student_mental_health.gold_length_of_stay_analysis

    UNION ALL

    -- Support sources

    SELECT
        CONCAT('Support: ', support_source),
        'All students',
        total_students,
        avg_depression_score,
        avg_social_connectedness,
        avg_acculturative_stress

    FROM workspace.student_mental_health.gold_support_analysis

    UNION ALL

    -- Demographic dimensions

    SELECT
        CONCAT('Demographic: ', demographic_dimension),
        'All students',
        total_students,
        avg_depression_score,
        avg_social_connectedness,
        avg_acculturative_stress

    FROM workspace.student_mental_health.gold_demographic_profiles
),

weighted_means AS (

    SELECT
        validation_check,
        analysis_population,

        SUM(total_students * avg_depression_score)
            / NULLIF(SUM(total_students), 0)
            AS weighted_depression,

        SUM(total_students * avg_social_connectedness)
            / NULLIF(SUM(total_students), 0)
            AS weighted_social,

        SUM(total_students * avg_acculturative_stress)
            / NULLIF(SUM(total_students), 0)
            AS weighted_stress

    FROM aggregated_data

    GROUP BY
        validation_check,
        analysis_population
),

numerical_differences AS (

    SELECT
        w.validation_check,
        w.analysis_population,

        ABS(w.weighted_depression - r.ref_depression)
            AS depression_difference,

        ABS(w.weighted_social - r.ref_social)
            AS social_difference,

        ABS(w.weighted_stress - r.ref_stress)
            AS stress_difference

    FROM weighted_means AS w

    INNER JOIN reference_means AS r
        ON w.analysis_population = r.analysis_population
)

SELECT
    validation_check,
    analysis_population,

    ROUND(depression_difference, 6)
        AS depression_difference,

    ROUND(social_difference, 6)
        AS social_difference,

    ROUND(stress_difference, 6)
        AS stress_difference,

    CASE
        WHEN depression_difference <= 0.01
            AND social_difference <= 0.01
            AND stress_difference <= 0.01
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM numerical_differences

ORDER BY validation_check;
