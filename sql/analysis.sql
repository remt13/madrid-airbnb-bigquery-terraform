-- Analysis queries for the Madrid Airbnb project.
-- Run them in the BigQuery console, or with: bq query --use_legacy_sql=false "<query>"
-- Raw table: airbnb_madrid.listings   Clean view: airbnb_madrid.listings_clean

-- 1. Neighbourhoods per district (sanity check of the load: 128 rows in total)
SELECT neighbourhood_group, COUNT(*) AS neighbourhoods
FROM airbnb_madrid.neighbourhoods
GROUP BY neighbourhood_group
ORDER BY neighbourhoods DESC;

-- 2. Listings per district on the raw table (total: 23,109)
SELECT neighbourhood_group, COUNT(*) AS n_listings
FROM airbnb_madrid.listings
GROUP BY neighbourhood_group
ORDER BY n_listings DESC;

-- 3. Price coverage: how many listings have a price (18,785 with, 4,324 without)
SELECT COUNT(*) AS total, COUNT(price) AS with_price, COUNTIF(price IS NULL) AS without_price
FROM airbnb_madrid.listings;

-- 4. Price range and extreme values
SELECT MIN(price) AS cheapest, MAX(price) AS most_expensive
FROM airbnb_madrid.listings;

SELECT COUNTIF(price > 1000) AS over_1000,
       COUNTIF(price > 5000) AS over_5000,
       COUNTIF(price >= 15000) AS at_15000_or_more
FROM airbnb_madrid.listings;

-- 5. Effect of the price cut on the average (the median barely changes)
SELECT ROUND(AVG(price), 0) AS avg_all,
       ROUND(AVG(IF(price <= 5000, price, NULL)), 0) AS avg_max_5000,
       ROUND(AVG(IF(price <= 1000, price, NULL)), 0) AS avg_max_1000,
       APPROX_QUANTILES(price, 2)[OFFSET(1)] AS median
FROM airbnb_madrid.listings;

-- 6. Price by district on the clean view (listings above 5,000 per night removed)
SELECT neighbourhood_group,
       COUNT(price) AS priced,
       ROUND(AVG(price), 0) AS avg_price,
       APPROX_QUANTILES(price, 2)[OFFSET(1)] AS median_price
FROM airbnb_madrid.listings_clean
GROUP BY neighbourhood_group
ORDER BY median_price DESC;