-- Question: which locations are most expensive per sqft (min 20 listings)?
SELECT location,
       COUNT(*) AS listings,
       ROUND(AVG(price_per_sqft), 0) AS avg_pps
FROM houses
GROUP BY location
HAVING COUNT(*) >= 20
ORDER BY avg_pps DESC
LIMIT 10;

-- Question: how many listings fall in each price band?
SELECT CASE
         WHEN price < 50  THEN 'Under 50L'
         WHEN price < 100 THEN '50L - 1Cr'
         WHEN price < 200 THEN '1Cr - 2Cr'
         ELSE 'Above 2Cr'
       END AS price_band,
       COUNT(*) AS listings
FROM houses
GROUP BY price_band;

-- Question: how does each listing compare to its location average?
SELECT location, bhk, price_per_sqft,
       ROUND(AVG(price_per_sqft) OVER (PARTITION BY location), 0) AS loc_avg_pps
FROM houses;

-- Question: rank locations by average price per sqft
WITH loc_stats AS (
    SELECT location, AVG(price_per_sqft) AS avg_pps, COUNT(*) AS n
    FROM houses
    GROUP BY location
    HAVING COUNT(*) >= 20
)
SELECT location, ROUND(avg_pps, 0) AS avg_pps,
       RANK() OVER (ORDER BY avg_pps DESC) AS price_rank
FROM loc_stats;

-- Question: What is the average price and number
-- of property listings for each BHK category?

SELECT bhk,
       COUNT(*) AS total_listings,
       ROUND(AVG(price), 2) AS avg_price_lakhs,
       ROUND(AVG(total_sqft), 2) AS avg_sqft,
       ROUND(AVG(price_per_sqft), 2) AS avg_pps
FROM houses
GROUP BY bhk
ORDER BY bhk;

SELECT availability,
       COUNT(*) AS total_listings
FROM houses
GROUP BY availability
ORDER BY total_listings DESC;

-- Question 6: Compare property prices
-- based on availability status

SELECT
    CASE
        WHEN availability = 'Ready To Move'
            THEN 'Ready To Move'
        WHEN availability = 'Immediate Possession'
            THEN 'Immediate Possession'
        ELSE 'Scheduled Availability'
    END AS property_status,
    COUNT(*) AS total_listings,
    ROUND(AVG(price), 2) AS avg_price_lakhs,
    ROUND(AVG(total_sqft), 2) AS avg_sqft,
    ROUND(AVG(price_per_sqft), 2) AS avg_pps
FROM houses
GROUP BY property_status
ORDER BY avg_price_lakhs DESC;

-- Question 7: Which locations offer affordable
-- 2 BHK properties within 60 lakhs?

SELECT location,
       COUNT(*) AS total_listings,
       ROUND(AVG(price), 2) AS avg_price_lakhs,
       ROUND(MIN(price), 2) AS min_price_lakhs,
       ROUND(AVG(total_sqft), 2) AS avg_sqft,
       ROUND(AVG(price_per_sqft), 2) AS avg_pps
FROM houses
WHERE bhk = 2
      AND price <= 60
      AND location <> 'Other'
GROUP BY location
HAVING COUNT(*) >= 10
ORDER BY avg_price_lakhs ASC
LIMIT 10;

-- Question 8: Which locations offer the best value
-- based on low price per sqft and high listing count?

SELECT location,
       COUNT(*) AS total_listings,
       ROUND(AVG(price_per_sqft), 2) AS avg_pps,
       ROUND(AVG(price), 2) AS avg_price_lakhs,
       ROUND(AVG(total_sqft), 2) AS avg_sqft
FROM houses
WHERE location <> 'Other'
GROUP BY location
HAVING COUNT(*) >= 50
ORDER BY avg_pps ASC, total_listings DESC
LIMIT 10;

-- Question 9: How do property prices and
-- listing counts vary across different area types?

SELECT area_type,
       COUNT(*) AS total_listings,
       ROUND(AVG(price), 2) AS avg_price_lakhs,
       ROUND(AVG(total_sqft), 2) AS avg_sqft,
       ROUND(AVG(price_per_sqft), 2) AS avg_pps,
       ROUND(MIN(price), 2) AS min_price_lakhs,
       ROUND(MAX(price), 2) AS max_price_lakhs
FROM houses
GROUP BY area_type
ORDER BY total_listings DESC;

-- Question 10: Which properties are priced below
-- the average property price in their location?

SELECT h.location,
       h.bhk,
       h.total_sqft,
       h.price AS price_lakhs,
       h.price_per_sqft,
       ROUND(l.avg_price, 2) AS loc_avg_price
FROM houses AS h
INNER JOIN (
    SELECT location,
           AVG(price) AS avg_price
    FROM houses
    GROUP BY location
) AS l
ON h.location = l.location
WHERE h.price < l.avg_price
AND h.location <> 'Other'
ORDER BY h.price ASC
LIMIT 20;