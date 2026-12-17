-- Bangalore House Price Analysis
-- Database and table creation

CREATE DATABASE IF NOT EXISTS house_analysis;

USE house_analysis;

CREATE TABLE IF NOT EXISTS houses (
    area_type      VARCHAR(50),
    availability   VARCHAR(50),
    location       VARCHAR(100),
    size           VARCHAR(20),
    total_sqft     DECIMAL(10,2),
    bath           INT,
    balcony        INT,
    price          DECIMAL(10,2),
    bhk            INT,
    price_per_sqft DECIMAL(12,2)
);

-- Data imported using Table Data Import Wizard
-- Source: data/cleaned/houses_clean.csv

-- Verify imported data
SELECT COUNT(*) FROM houses;

SELECT * FROM houses LIMIT 10;

SHOW CREATE TABLE house_analysis.houses;