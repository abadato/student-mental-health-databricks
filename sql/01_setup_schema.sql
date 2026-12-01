
-- Project: International Student Mental Health
-- Platform: Databricks
-- Step 01: Environment setup

-- Create project schema
CREATE SCHEMA IF NOT EXISTS
    workspace.student_mental_health;

-- Create volume for original source data
CREATE VOLUME IF NOT EXISTS
    workspace.student_mental_health.raw_data
COMMENT 'Original source data for the international student mental health analytics project';

-- Verify schema creation
SHOW SCHEMAS IN workspace;

-- Verify volume creation
SHOW VOLUMES IN workspace.student_mental_health;
