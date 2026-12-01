-- =====================================================
-- Project: International Student Mental Health Analytics
-- Phase 8: AI-Assisted Analytics with Databricks Genie
-- Purpose: Curated SQL examples for Genie
-- =====================================================


-- =====================================================
-- Example 01: Regional Demographic Analysis
-- =====================================================

-- Question:
-- How do average depression, social connectedness
-- and acculturative stress scores differ across regions
-- for all eligible students?

-- Validation:
-- Initial AI-generated query incorrectly selected
-- international_students instead of total_students.
--
-- Correction:
-- Use total_students to ensure population consistency
-- between student counts and regional mean scores.
--
-- Expected result:
-- 5 regional categories, 268 students in total.

SELECT
    demographic_category AS region,
    total_students AS students,
    ROUND(avg_depression_score, 2) AS avg_depression_score,
    ROUND(avg_social_connectedness, 2) AS avg_social_connectedness,
    ROUND(avg_acculturative_stress, 2) AS avg_acculturative_stress
FROM workspace.student_mental_health.gold_demographic_profiles
WHERE demographic_dimension = 'Region'
ORDER BY students DESC;

SELECT
    stay_group,
    total_students,
    sample_percentage,
    avg_depression_score,
    sd_depression_score,
    median_depression_score
FROM workspace.student_mental_health.gold_length_of_stay_analysis
ORDER BY stay_group_order;


SELECT
  total_students,
  international_students,
  domestic_students,
  international_percentage,
  avg_age,
  avg_length_of_stay,
  avg_depression_score,
  avg_social_connectedness,
  avg_acculturative_stress
FROM
  workspace.student_mental_health.gold_overall_kpis;

  -- =====================================================
-- Example 04: International vs. Domestic Comparison
-- =====================================================

-- Question:
-- How do depression, social connectedness, and
-- acculturative stress scores differ between
-- international and domestic students?

-- Analytical scope:
-- International students (N = 201).
-- Domestic students (N = 67).
--
-- Expected result:
-- 2 rows and 10 columns.
--
-- Methodological considerations:
-- Unequal group sizes.
-- Descriptive comparisons only.
-- No causal or statistical significance claims.

SELECT
    student_type,
    total_students,
    sample_percentage,
    avg_depression_score,
    sd_depression_score,
    median_depression_score,
    avg_social_connectedness,
    sd_social_connectedness,
    avg_acculturative_stress,
    sd_acculturative_stress
FROM workspace.student_mental_health.gold_student_type_comparison
ORDER BY total_students DESC;


SELECT
    analysis_group,
    total_students,
    corr_depression_social,
    corr_depression_stress,
    corr_social_stress,
    corr_stay_depression,
    corr_stay_social,
    corr_stay_stress
FROM workspace.student_mental_health.gold_correlation_analysis
ORDER BY
    CASE analysis_group
        WHEN 'All students' THEN 1
        WHEN 'International' THEN 2
        WHEN 'Domestic' THEN 3
        ELSE 4
    END;

   
   SELECT
    support_source,
    response_label,
    total_students,
    response_percentage,
    avg_depression_score,
    sd_depression_score,
    median_depression_score,
    avg_social_connectedness,
    sd_social_connectedness,
    avg_acculturative_stress,
    sd_acculturative_stress
FROM workspace.student_mental_health.gold_support_analysis
ORDER BY support_source, response_label;