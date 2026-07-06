-- =============================================
-- NYC Restaurant Intelligence Project
-- 05_location_opportunity.sql - Location Opportunity Score
-- =============================================

USE DATABASE nyc_restaurants;
USE SCHEMA mart;

CREATE OR REPLACE TABLE mart_location_opportunity AS
WITH zipcode_stats AS (
    SELECT
        zipcode,
        borough,
        COUNT(DISTINCT restaurant_id)                    AS total_restaurants,
        ROUND(AVG(avg_inspection_score), 2)             AS avg_area_score,
        ROUND(AVG(critical_violation_rate), 2)          AS avg_critical_rate,
        SUM(CASE WHEN avg_inspection_score <= 13
            THEN 1 ELSE 0 END)                          AS grade_a_restaurants
    FROM nyc_restaurants.mart.mart_restaurant_scores
    WHERE zipcode IS NOT NULL AND zipcode != '00000'
    GROUP BY zipcode, borough
),
scored AS (
    SELECT
        *,
        ROUND(grade_a_restaurants / NULLIF(total_restaurants, 0) * 100, 2) AS pct_grade_a,
        RANK() OVER (ORDER BY total_restaurants ASC)    AS low_competition_rank,
        RANK() OVER (ORDER BY avg_area_score ASC)       AS best_health_rank
    FROM zipcode_stats
    WHERE total_restaurants >= 10
)
SELECT
    zipcode,
    borough,
    total_restaurants,
    avg_area_score,
    avg_critical_rate,
    pct_grade_a,
    low_competition_rank,
    best_health_rank,
    ROUND((low_competition_rank + best_health_rank) / 2.0, 2) AS opportunity_score
FROM scored
ORDER BY opportunity_score ASC
LIMIT 20;