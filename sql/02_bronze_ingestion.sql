
-- Project: International Student Mental Health
-- Step 02: Bronze layer - Data ingestion

-- Verify uploaded source file
LIST '/Volumes/workspace/student_mental_health/raw_data/';

-- Preview original CSV data
SELECT *
FROM read_files(
    '/Volumes/workspace/student_mental_health/raw_data/datalab_export_student.csv',
    format => 'csv',
    header => true,
    inferSchema => false
)
LIMIT 10;

-- Create managed Bronze Delta table
CREATE TABLE IF NOT EXISTS
    workspace.student_mental_health.bronze_students_raw
USING DELTA
COMMENT 'Raw international student mental health data'
AS
SELECT *
FROM read_files(
    '/Volumes/workspace/student_mental_health/raw_data/datalab_export_student.csv',
    format => 'csv',
    header => true,
    inferSchema => false
);

-- Verify number of records
SELECT COUNT(*) AS total_records
FROM workspace.student_mental_health.bronze_students_raw;

-- Inspect column names and data types
DESCRIBE TABLE
    workspace.student_mental_health.bronze_students_raw;

-- Inspect Delta table metadata
DESCRIBE DETAIL
    workspace.student_mental_health.bronze_students_raw;
