-- =============================================
-- NYC Restaurant Intelligence Project
-- 02_staging.sql - Stage Setup & Staging Layer
-- =============================================

USE DATABASE nyc_restaurants;
USE SCHEMA raw;

-- Create stage for CSV ingestion
CREATE OR REPLACE STAGE restaurant_stage
  FILE_FORMAT = (
    TYPE = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    SKIP_HEADER = 1
    NULL_IF = ('', 'NULL', 'N/A')
    EMPTY_FIELD_AS_NULL = TRUE
  );

-- =============================================
-- Build staging table with cleaned, typed data
-- =============================================

USE SCHEMA staging;

CREATE OR REPLACE TABLE stg_restaurant_inspections AS
SELECT
    camis                                           AS restaurant_id,
    UPPER(TRIM(dba))                               AS restaurant_name,
    UPPER(TRIM(boro))                              AS borough,
    TRIM(building)                                 AS building,
    UPPER(TRIM(street))                            AS street,
    LPAD(TRIM(zipcode), 5, '0')                   AS zipcode,
    TRIM(phone)                                    AS phone,
    UPPER(TRIM(cuisine_description))               AS cuisine_type,
    TRY_TO_DATE(inspection_date, 'MM/DD/YYYY')    AS inspection_date,
    TRIM(action)                                   AS action,
    TRIM(violation_code)                           AS violation_code,
    UPPER(TRIM(violation_description))             AS violation_description,
    TRIM(critical_flag)                            AS critical_flag,
    TRY_TO_NUMBER(score)                           AS inspection_score,
    TRIM(grade)                                    AS grade,
    TRY_TO_DATE(grade_date, 'MM/DD/YYYY')         AS grade_date,
    TRY_TO_DATE(record_date, 'MM/DD/YYYY')        AS record_date,
    TRIM(inspection_type)                          AS inspection_type,
    YEAR(TRY_TO_DATE(inspection_date, 'MM/DD/YYYY')) AS inspection_year,
    MONTH(TRY_TO_DATE(inspection_date, 'MM/DD/YYYY')) AS inspection_month,
    CASE
        WHEN TRIM(grade) = 'A' THEN 1
        WHEN TRIM(grade) = 'B' THEN 2
        WHEN TRIM(grade) = 'C' THEN 3
        ELSE NULL
    END                                            AS grade_rank,
    CASE
        WHEN TRIM(critical_flag) = 'Critical' THEN 1
        ELSE 0
    END                                            AS is_critical
FROM nyc_restaurants.mart.restaurant_inspections
WHERE camis IS NOT NULL
  AND dba IS NOT NULL
  AND TRY_TO_DATE(inspection_date, 'MM/DD/YYYY') IS NOT NULL;