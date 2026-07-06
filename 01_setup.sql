-- =============================================
-- NYC Restaurant Intelligence Project
-- 01_setup.sql - Database & Schema Setup
-- =============================================

CREATE DATABASE nyc_restaurants;
USE DATABASE nyc_restaurants;

CREATE SCHEMA raw;
CREATE SCHEMA staging;
CREATE SCHEMA mart;

CREATE WAREHOUSE restaurants_wh
  WAREHOUSE_SIZE = 'X-SMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE;

USE WAREHOUSE restaurants_wh;