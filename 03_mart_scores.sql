-- =============================================
-- NYC Restaurant Intelligence Project
-- 03_mart_scores.sql - Mart Layer & Window Functions
-- =============================================

USE DATABASE nyc_restaurants;
USE SCHEMA mart;

CREATE OR REPLACE TABLE mart_restaurant_scores AS
WITH violation_counts AS (
    SELECT
        restaurant_id,
        restaurant_name,
        borough,
        zipcode,
        cuisine_type,
        COUNT(*)                    AS total_inspections,
        SUM(is_critical)            AS total_critical_violations,
        AVG(inspection_score)       AS avg_score,
        MIN(inspection_score)       AS best_score,
        MAX(inspection_score)       AS worst_score
    FROM nyc_restaurants.staging.stg_restaurant_inspections
    WHERE inspection_score IS NOT NULL
    GROUP BY 1,2,3,4,5
),
ranked AS (
    SELECT
        *,
        ROUND(total_critical_violations / NULLIF(total_inspections, 0) * 100, 2) AS critical_violation_rate,
        RANK() OVER (PARTITION BY borough ORDER BY avg_score ASC)       AS rank_in_borough,
        RANK() OVER (PARTITION BY zipcode ORDER BY avg_score ASC)       AS rank_in_zipcode,
        RANK() OVER (PARTITION BY cuisine_type ORDER BY avg_score ASC)  AS rank_in_cuisine,
        PERCENT_RANK() OVER (ORDER BY avg_score ASC)                    AS overall_percentile
    FROM violation_counts
)
SELECT
    restaurant_id,
    restaurant_name,
    borough,
    zipcode,
    cuisine_type,
    total_inspections,
    total_critical_violations,
    ROUND(avg_score, 2)             AS avg_inspection_score,
    best_score,
    worst_score,
    critical_violation_rate,
    rank_in_borough,
    rank_in_zipcode,
    rank_in_cuisine,
    ROUND(overall_percentile * 100, 2) AS overall_percentile
FROM ranked;