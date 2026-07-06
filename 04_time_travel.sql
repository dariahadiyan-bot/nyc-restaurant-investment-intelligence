-- =============================================
-- NYC Restaurant Intelligence Project
-- 04_time_travel.sql - Snowflake Time Travel Demo
-- =============================================

USE DATABASE nyc_restaurants;
USE SCHEMA mart;

-- Borough health ranking (current state)
SELECT
    borough,
    ROUND(AVG(avg_inspection_score), 2) AS avg_score,
    COUNT(*) AS restaurant_count
FROM nyc_restaurants.mart.mart_restaurant_scores
GROUP BY borough
ORDER BY avg_score;

-- Time travel: query table as it existed 60 seconds ago
SELECT COUNT(*)
FROM nyc_restaurants.mart.mart_restaurant_scores
AT (OFFSET => -60);